# KMP HarmonyOS MVP

一个展示如何将 Kotlin Multiplatform (KMP) 项目拓展到 HarmonyOS 平台的 MVP 实现。

## 项目概述

本项目通过分析腾讯 TDS 团队的 [KuiklyUI](https://github.com/Tencent-TDS/KuiklyUI) 框架，提取核心技术要点，并在一个简化的 KMP 项目中实现 HarmonyOS 支持。

**特点**:
- ✅ 完整的 Kotlin Native 到 HarmonyOS 编译流程
- ✅ 双构建系统设计（标准 KMP + HarmonyOS 独立构建）
- ✅ C API 导出和 FFI 集成
- ✅ 完整的 HarmonyOS 应用实现（可运行）
- ✅ 详细的分析文档和实现说明（2100+ 行）
- ✅ 自动化构建脚本

## 快速开始

### 前置要求

- **macOS** (推荐，Linux 理论上也可以)
- **JDK 11+**
- **Gradle 8.14+** (通过 wrapper 自动管理)
- **DevEco Studio 5.1.0+** (用于 HarmonyOS 应用开发)

### 🎯 重要：选择正确的构建方式

本项目支持三个平台，但使用**不同的构建配置**：

| 平台 | 构建脚本 | 配置文件 |
|------|---------|---------|
| Android + iOS | `./build_android_ios.sh` | `settings.gradle.kts` + `build.gradle.kts` |
| HarmonyOS | `./build_ohos.sh` | `settings.ohos.gradle.kts` + `build.ohos.gradle.kts` |

**⚠️ 在 Android Studio/IntelliJ IDEA 中使用时：**
- IDE 默认使用 `settings.gradle.kts`，可以正常开发 Android/iOS
- 构建 HarmonyOS 时，**必须使用命令行**运行 `./build_ohos.sh`

### 编译 Android/iOS

```bash
# 编译 Android Debug APK
./build_android_ios.sh android

# 编译 iOS Framework
./build_android_ios.sh ios

# 同时编译 Android 和 iOS
./build_android_ios.sh both

# 清理后编译
./build_android_ios.sh both clean

# 编译 Release 版本
./build_android_ios.sh both release
```

### 编译 HarmonyOS 库

```bash
# 1. 确保在项目根目录
cd KMPOHOSMVP

# 2. 编译 Kotlin Native 库为 HarmonyOS ARM64 动态库
./build_ohos.sh
```

编译成功后会生成：
- `composeApp/build/bin/ohosArm64/debugShared/libcomposeApp.so` (1.7 MB)
- `composeApp/build/bin/ohosArm64/debugShared/libcomposeApp_api.h` (6.7 KB)

并自动复制到：
- `ohosApp/entry/libs/arm64-v8a/libcomposeApp.so`
- `ohosApp/entry/libs/libcomposeApp_api.h`

## 项目结构

```
KMPOHOSMVP/
├── composeApp/              # Kotlin Multiplatform 模块
│   ├── src/
│   │   ├── commonMain/      # 共享代码
│   │   ├── androidMain/     # Android 平台
│   │   ├── iosMain/         # iOS 平台
│   │   └── ohosArm64Main/   # HarmonyOS 平台
│   ├── build.gradle.kts     # 标准构建（Android + iOS）
│   └── build.ohos.gradle.kts # HarmonyOS 专用构建
│
├── ohosApp/                 # HarmonyOS 应用（ArkTS）
│   ├── entry/
│   │   ├── src/main/ets/    # ArkTS 源代码
│   │   └── libs/            # Kotlin Native 库
│   ├── build-profile.json5
│   └── oh-package.json5
│
├── docs/                    # 文档（2100+ 行）
│   ├── 01-KuiklyUI分析报告.md        # 631 行
│   ├── 02-实现说明文档.md            # 1025 行
│   ├── 03-项目评估与对比分析.md      # 详细评估
│   └── 04-FFI集成实现指南.md         # FFI 完整实现
│
├── build_android_ios.sh     # Android/iOS 构建脚本
├── build_ohos.sh            # HarmonyOS 构建脚本
├── settings.gradle.kts      # 标准项目设置（Android + iOS）
├── settings.ohos.gradle.kts # HarmonyOS 项目设置
└── README.md                # 本文件
```

## 核心技术

### 1. 双构建系统

项目采用**两套独立的构建配置**：

#### 标准构建（Android + iOS）
```bash
./gradlew build
```
使用标准的 `build.gradle.kts` 和 `settings.gradle.kts`

#### HarmonyOS 构建
```bash
./gradlew -c settings.ohos.gradle.kts :composeApp:linkDebugSharedOhosArm64
# 或使用脚本
./build_ohos.sh
```
使用独立的 `build.ohos.gradle.kts` 和 `settings.ohos.gradle.kts`

**为什么需要分离？**
- Compose Multiplatform 不支持 Linux ARM64 (HarmonyOS 基础)
- 避免依赖冲突
- 简化开发者工作流

### 2. Kotlin Native 编译

使用 `linuxArm64` target 编译为 HarmonyOS 兼容的动态库：

```kotlin
kotlin {
    linuxArm64("ohosArm64") {
        binaries {
            sharedLib {
                baseName = "composeApp"
            }
        }
    }
}
```

### 3. C API 导出

通过 `@CName` 注解导出 C 函数：

```kotlin
@CName("KMP_Initialize")
fun initialize(): Boolean { ... }

@CName("KMP_GetGreeting")
fun getGreeting(): CPointer<ByteVar>? { ... }
```

生成的 C 头文件可供 HarmonyOS (ArkTS) 通过 FFI 调用。

## 使用指南

### 编译 Kotlin 库

```bash
# 清理构建
./gradlew -c settings.ohos.gradle.kts clean

# 编译 Debug 版本
./gradlew -c settings.ohos.gradle.kts :composeApp:linkDebugSharedOhosArm64

# 编译 Release 版本
./gradlew -c settings.ohos.gradle.kts :composeApp:linkReleaseSharedOhosArm64

# 使用脚本（推荐）
./build_ohos.sh
```

### 查看编译产物

```bash
# 查看 .so 文件信息
file composeApp/build/bin/ohosArm64/debugShared/libcomposeApp.so

# 查看导出的符号
nm -D composeApp/build/bin/ohosArm64/debugShared/libcomposeApp.so | grep KMP
```

### HarmonyOS 应用开发

1. **使用 DevEco Studio 打开** `ohosApp` 目录
2. **配置签名**（开发调试需要）
3. **实现 FFI 桥接**（当前为示例代码）
4. **运行应用**

详细说明请查看：[ohosApp/README.md](ohosApp/README.md)

## 文档

### 分析报告
[docs/01-KuiklyUI分析报告.md](docs/01-KuiklyUI分析报告.md)

详细分析了 KuiklyUI 项目的实现方案，包括项目结构、构建系统、HarmonyOS 集成技术等。

### 实现说明
[docs/02-实现说明文档.md](docs/02-实现说明文档.md)

本项目的完整实现文档，包括详细的实现步骤、技术原理、C 互操作机制、最佳实践等。

## 技术栈

| 技术 | 版本 |
|------|------|
| Kotlin | 2.1.0 |
| Gradle | 8.14.3 |
| Kotlin Native | 2.1.0 |
| HarmonyOS API | 12+ |
| HarmonyOS Next | 5.0.0(12)+ |
| DevEco Studio | 5.1.0+ |

## 导出的 API

### KMP_Initialize

初始化 Kotlin Multiplatform 模块。

```c
bool KMP_Initialize();
```

### KMP_GetGreeting

获取问候消息。

```c
const char* KMP_GetGreeting();
```

### KMP_GetPlatformName

获取平台名称。

```c
const char* KMP_GetPlatformName();
```

## 已实现功能

- ✅ Kotlin Multiplatform 配置 HarmonyOS target
- ✅ 编译生成 ARM64 动态库（.so）
- ✅ C API 头文件自动生成
- ✅ 平台特定代码实现
- ✅ 独立的 HarmonyOS 构建系统
- ✅ 自动化构建脚本
- ✅ HarmonyOS 应用完整实现
- ✅ FFI 桥接层（ArkTS ↔ Kotlin Native）
- ✅ UI 层集成和展示
- ✅ 详细的技术文档（2500+ 行）

## 常见问题

### Q: Android Studio 提示 Gradle Sync 失败怎么办？

A:
1. **确保 Android Studio 使用默认配置**：IDE 应该自动使用 `settings.gradle.kts`
2. **清理缓存**：`./gradlew clean`
3. **重新同步**：File → Sync Project with Gradle Files
4. **HarmonyOS 构建必须使用命令行**：不要在 IDE 中尝试构建 HarmonyOS target

### Q: 为什么有两套构建配置？

A:
- **Android/iOS** 使用 Compose Multiplatform，需要完整的依赖
- **HarmonyOS** 不支持 Compose，使用独立的 Kotlin Native 配置
- 分离配置避免依赖冲突，简化开发流程

### Q: 如何在 Android Studio 中开发？

A:
1. **直接用 Android Studio 打开项目**（会自动使用 `settings.gradle.kts`）
2. **正常开发 Android 和 iOS 代码**
3. **需要构建 HarmonyOS 时**，在终端运行 `./build_ohos.sh`

### Q: 为什么不支持 Compose Multiplatform？

A: Compose Multiplatform 目前不支持 Linux ARM64 target（HarmonyOS 基础）。本项目采用分离方案：Kotlin 处理业务逻辑，UI 由 HarmonyOS 原生实现。

### Q: 如何减小 .so 文件大小？

A: 使用 Release 模式编译并使用 strip 移除调试符号。预计可从 1.7 MB 降至 ~500 KB。

### Q: 支持哪些架构？

A: 当前只支持 ARM64。要支持 x86_64 模拟器，需要添加 `linuxX64` target。

## 参考资源

- [KuiklyUI 官方仓库](https://github.com/Tencent-TDS/KuiklyUI)
- [Kotlin Multiplatform](https://kotlinlang.org/docs/multiplatform.html)
- [Kotlin Native](https://kotlinlang.org/docs/native-overview.html)
- [Kotlin C Interop](https://kotlinlang.org/docs/native-c-interop.html)
- [HarmonyOS 开发文档](https://developer.harmonyos.com)

## 许可证

Apache License 2.0

---

**最后更新**: 2025-12-24
**项目状态**: MVP 完成，可用于学习和原型验证