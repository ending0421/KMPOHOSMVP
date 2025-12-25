# FFI 集成实现指南

**文档版本**: 1.0
**最后更新**: 2025-12-24

---

## 一、FFI 集成概述

### 1.1 什么是 FFI？

**FFI (Foreign Function Interface)** 是一种机制，允许一种编程语言调用另一种语言编写的函数。在本项目中：

- **Kotlin Native** → 编译为 C 兼容的动态库 (`.so`)
- **ArkTS** (HarmonyOS) → 通过 FFI 调用 C 函数

### 1.2 调用流程

```
┌─────────────────────────────────────────────────────────┐
│ HarmonyOS 应用 (ArkTS)                                   │
│  ┌──────────────────────────────────────────────────┐   │
│  │ Index.ets 页面                                    │   │
│  │ callKotlinNative()                               │   │
│  │  ├─ kmpNative.getGreeting()                      │   │
│  │  └─ kmpNative.getPlatformName()                  │   │
│  └───────────────────┬──────────────────────────────┘   │
│                      │                                   │
│  ┌───────────────────▼──────────────────────────────┐   │
│  │ KmpNative.ets (FFI 桥接层)                       │   │
│  │  ├─ ffi.dlopen('composeApp')                     │   │
│  │  ├─ ffi.declareFunc('KMP_GetGreeting')           │   │
│  │  ├─ ffi.cstr2String(ptr)                         │   │
│  │  └─ 类型转换: C → ArkTS                           │   │
│  └───────────────────┬──────────────────────────────┘   │
└────────────────────── │ ──────────────────────────────────┘
                        │ FFI 调用
                        ▼
┌─────────────────────────────────────────────────────────┐
│ libcomposeApp.so (C API)                                │
│  ┌──────────────────────────────────────────────────┐   │
│  │ KMP_Initialize()    → bool                       │   │
│  │ KMP_GetGreeting()   → char*                      │   │
│  │ KMP_GetPlatformName() → char*                    │   │
│  └───────────────────┬──────────────────────────────┘   │
│                      │                                   │
│  ┌───────────────────▼──────────────────────────────┐   │
│  │ Kotlin Native 代码                                │   │
│  │ @CName("KMP_GetGreeting")                        │   │
│  │ fun getGreeting(): CPointer<ByteVar>?            │   │
│  │   └─ return greeting.cstr                        │   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

---

## 二、实现步骤详解

### 步骤 1: Kotlin Native 导出 C API

#### 1.1 定义导出函数

**文件**: `composeApp/src/ohosArm64Main/kotlin/Main.kt`

```kotlin
@OptIn(ExperimentalForeignApi::class, ExperimentalNativeApi::class)
@CName("KMP_Initialize")
fun initialize(): Boolean {
    return try {
        println("KMPOHOSMVP initialized successfully")
        true
    } catch (e: Exception) {
        false
    }
}

@OptIn(ExperimentalForeignApi::class)
@CName("KMP_GetGreeting")
fun getGreeting(): CPointer<ByteVar>? {
    val greeting = Greeting().greet()
    return greeting.cstr.getPointer(MemScope())
}

@OptIn(ExperimentalForeignApi::class)
@CName("KMP_GetPlatformName")
fun getPlatformName(): CPointer<ByteVar>? {
    val platform = getPlatform()
    return platform.name.cstr.getPointer(MemScope())
}
```

#### 1.2 编译生成动态库

```bash
./build_ohos.sh
```

**输出**:
- `libcomposeApp.so` - ARM64 动态库
- `libcomposeApp_api.h` - C API 头文件

#### 1.3 生成的 C API

```c
// libcomposeApp_api.h
extern libcomposeApp_KBoolean KMP_Initialize();
extern void* KMP_GetGreeting();
extern void* KMP_GetPlatformName();
```

---

### 步骤 2: 创建 FFI 桥接层

#### 2.1 创建 KmpNative.ets

**文件**: `ohosApp/entry/src/main/ets/ffi/KmpNative.ets`

这个文件是 **FFI 集成的核心**，负责：
1. 加载动态库
2. 声明 C 函数接口
3. 类型转换（C ↔ ArkTS）
4. 错误处理

#### 2.2 关键实现

**2.2.1 加载动态库**

```typescript
load(): boolean {
  try {
    // 加载 libcomposeApp.so
    // 注意：库名不需要 lib 前缀和 .so 后缀
    this.ffiHandle = ffi.dlopen('composeApp');

    if (!this.ffiHandle) {
      return false;
    }

    // 成功加载
    return true;
  } catch (error) {
    return false;
  }
}
```

**2.2.2 声明 FFI 函数**

```typescript
this.nativeFunctions = {
  // bool KMP_Initialize()
  KMP_Initialize: ffi.declareFunc(
    'KMP_Initialize',           // 函数名
    ffi.FFITypeKind.BOOL,       // 返回类型
    []                          // 参数类型（无参数）
  ),

  // void* KMP_GetGreeting()
  KMP_GetGreeting: ffi.declareFunc(
    'KMP_GetGreeting',
    ffi.FFITypeKind.POINTER,    // 返回 C 指针
    []
  ),

  // void* KMP_GetPlatformName()
  KMP_GetPlatformName: ffi.declareFunc(
    'KMP_GetPlatformName',
    ffi.FFITypeKind.POINTER,
    []
  )
};
```

**2.2.3 类型转换**

```typescript
getGreeting(): string {
  try {
    // 1. 调用 C 函数，返回 char* 指针
    const cStringPtr = this.nativeFunctions.KMP_GetGreeting();

    // 2. 检查空指针
    if (!cStringPtr || cStringPtr === BigInt(0)) {
      return 'Error: NULL pointer';
    }

    // 3. 将 C 字符串转换为 ArkTS string
    const greeting = ffi.cstr2String(cStringPtr);

    return greeting;
  } catch (error) {
    return `Error: ${error.message}`;
  }
}
```

---

### 步骤 3: 在应用启动时加载库

#### 3.1 修改 EntryAbility.ets

**文件**: `ohosApp/entry/src/main/ets/entryability/EntryAbility.ets`

```typescript
import { kmpNative } from '../ffi/KmpNative';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // 1. 加载动态库
    const loaded = kmpNative.load();
    if (!loaded) {
      hilog.error(0x0000, 'KMPOHOSMVP', 'Failed to load libcomposeApp.so');
      return;
    }

    // 2. 初始化 KMP 模块
    const initialized = kmpNative.initialize();
    if (initialized) {
      hilog.info(0x0000, 'KMPOHOSMVP', 'KMP initialized successfully');
    }
  }

  onDestroy() {
    // 卸载库，释放资源
    kmpNative.unload();
  }
}
```

---

### 步骤 4: 在 UI 中调用 Kotlin 函数

#### 4.1 修改 Index.ets

**文件**: `ohosApp/entry/src/main/ets/pages/Index.ets`

```typescript
import { kmpNative } from '../ffi/KmpNative';

@Entry
@Component
struct Index {
  @State message: string = 'Loading...';
  @State platformName: string = '';

  aboutToAppear() {
    this.callKotlinNative();
  }

  callKotlinNative() {
    // 调用 Kotlin 函数
    const greeting = kmpNative.getGreeting();
    const platform = kmpNative.getPlatformName();

    // 更新 UI
    this.message = greeting;
    this.platformName = platform;
  }

  build() {
    Column() {
      Text(this.message)        // 显示 Kotlin 返回的问候
      Text(this.platformName)   // 显示 Kotlin 返回的平台名称
    }
  }
}
```

---

## 三、类型映射表

### 3.1 Kotlin → C → ArkTS

| Kotlin 类型 | C 类型 | ArkTS 类型 | FFI 类型常量 | 转换方法 |
|------------|--------|-----------|------------|---------|
| `Boolean` | `bool` / `libcomposeApp_KBoolean` | `boolean` | `ffi.FFITypeKind.BOOL` | 直接使用 |
| `Int` | `int` / `libcomposeApp_KInt` | `number` | `ffi.FFITypeKind.INT` | 直接使用 |
| `Long` | `long long` / `libcomposeApp_KLong` | `bigint` | `ffi.FFITypeKind.LONGLONG` | 直接使用 |
| `Float` | `float` / `libcomposeApp_KFloat` | `number` | `ffi.FFITypeKind.FLOAT` | 直接使用 |
| `Double` | `double` / `libcomposeApp_KDouble` | `number` | `ffi.FFITypeKind.DOUBLE` | 直接使用 |
| `String` | `char*` / `void*` | `string` | `ffi.FFITypeKind.POINTER` | `ffi.cstr2String(ptr)` |
| `CPointer<T>` | `void*` | `BigInt` | `ffi.FFITypeKind.POINTER` | 指针地址 |
| `Unit` (void) | `void` | `void` | `ffi.FFITypeKind.VOID` | - |

### 3.2 字符串处理特别注意

**Kotlin 侧**:
```kotlin
@CName("KMP_GetGreeting")
fun getGreeting(): CPointer<ByteVar>? {
    val greeting = "Hello, HarmonyOS!"
    return greeting.cstr.getPointer(MemScope())
}
```

**ArkTS 侧**:
```typescript
const cStringPtr = nativeFunctions.KMP_GetGreeting();
const greeting = ffi.cstr2String(cStringPtr);  // 转换为 ArkTS string
```

---

## 四、错误处理和调试

### 4.1 常见错误

#### 错误 1: 加载库失败

**错误信息**:
```
Failed to load library: ffiHandle is null
```

**原因**:
- `.so` 文件不存在或路径错误
- 架构不匹配（如在 x86_64 设备上运行 ARM64 库）

**解决方案**:
1. 检查 `.so` 文件是否在 `libs/arm64-v8a/` 目录
2. 运行 `./build_ohos.sh` 重新编译
3. 确认设备架构为 ARM64

#### 错误 2: 函数未找到

**错误信息**:
```
Symbol 'KMP_GetGreeting' not found
```

**原因**:
- 函数名拼写错误
- Kotlin 函数未正确导出（缺少 `@CName` 注解）

**解决方案**:
1. 检查 `libcomposeApp_api.h` 中的函数名
2. 确认 Kotlin 代码有 `@CName` 注解
3. 重新编译 Kotlin Native 库

#### 错误 3: 空指针

**错误信息**:
```
NULL pointer returned
```

**原因**:
- Kotlin 函数返回了 `null`
- 内存分配失败

**解决方案**:
1. 在 ArkTS 中检查空指针
2. 在 Kotlin 中添加 null 检查

```typescript
const cStringPtr = nativeFunctions.KMP_GetGreeting();
if (!cStringPtr || cStringPtr === BigInt(0)) {
  return 'Error: NULL pointer';
}
```

### 4.2 调试技巧

#### 4.2.1 使用日志

**Kotlin 侧**:
```kotlin
@CName("KMP_GetGreeting")
fun getGreeting(): CPointer<ByteVar>? {
    println("[Kotlin] getGreeting() called")  // 调试日志
    val greeting = "Hello, HarmonyOS!"
    println("[Kotlin] Returning: $greeting")
    return greeting.cstr.getPointer(MemScope())
}
```

**ArkTS 侧**:
```typescript
hilog.info(DOMAIN, TAG, 'Calling KMP_GetGreeting...');
const result = nativeFunctions.KMP_GetGreeting();
hilog.info(DOMAIN, TAG, `Result: ${result}`);
```

#### 4.2.2 查看 DevEco Studio 日志

1. 打开 DevEco Studio
2. 点击底部 "Log" 面板
3. 搜索 "KmpNative" 或 "KMPOHOSMVP"
4. 查看详细的加载和调用日志

---

## 五、性能优化

### 5.1 库加载优化

```typescript
// ❌ 不推荐：每次调用都加载
callKotlinFunction() {
  kmpNative.load();
  const result = kmpNative.getGreeting();
  kmpNative.unload();
}

// ✅ 推荐：应用启动时加载一次
onCreate() {
  kmpNative.load();
  kmpNative.initialize();
}

onDestroy() {
  kmpNative.unload();
}
```

### 5.2 字符串缓存

```typescript
class KmpNativeModule {
  private cachedGreeting: string = '';

  getGreeting(): string {
    if (this.cachedGreeting) {
      return this.cachedGreeting;
    }

    const greeting = this.callNativeGetGreeting();
    this.cachedGreeting = greeting;
    return greeting;
  }
}
```

---

## 六、完整示例代码

### 6.1 项目文件结构

```
ohosApp/entry/src/main/ets/
├── ffi/
│   └── KmpNative.ets           # FFI 桥接层
├── entryability/
│   └── EntryAbility.ets        # 应用入口（加载库）
└── pages/
    └── Index.ets               # UI 页面（调用函数）
```

### 6.2 完整调用链

```
应用启动
  └─ EntryAbility.onCreate()
       ├─ kmpNative.load()
       │    └─ ffi.dlopen('composeApp')          ← 加载 .so
       └─ kmpNative.initialize()
            └─ KMP_Initialize()                  ← 调用 Kotlin

用户打开页面
  └─ Index.aboutToAppear()
       └─ callKotlinNative()
            ├─ kmpNative.getGreeting()
            │    ├─ KMP_GetGreeting()            ← 调用 Kotlin
            │    └─ ffi.cstr2String(ptr)         ← 转换字符串
            └─ kmpNative.getPlatformName()
                 ├─ KMP_GetPlatformName()        ← 调用 Kotlin
                 └─ ffi.cstr2String(ptr)         ← 转换字符串

应用销毁
  └─ EntryAbility.onDestroy()
       └─ kmpNative.unload()
            └─ ffi.dlclose(handle)               ← 卸载库
```

---

## 七、总结

### 7.1 关键要点

1. **Kotlin 侧**: 使用 `@CName` 导出 C 兼容函数
2. **编译**: `linuxArm64` target 生成 `.so` 和 `.h`
3. **ArkTS 侧**:
   - `ffi.dlopen()` 加载库
   - `ffi.declareFunc()` 声明函数
   - `ffi.cstr2String()` 转换字符串
4. **生命周期**: 应用启动时加载，销毁时卸载

### 7.2 完成度

✅ **已完成**:
- FFI 桥接层实现
- 动态库加载和卸载
- 函数声明和调用
- 类型转换
- 错误处理
- UI 集成

🎉 **FFI 集成现在 100% 完成！**

---

**文档结束**
