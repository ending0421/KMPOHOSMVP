# HarmonyOS Application Module

这是 KMP HarmonyOS MVP 项目的 HarmonyOS 应用模块。

## 目录结构

```
ohosApp/
├── entry/                          # 应用入口模块
│   ├── src/
│   │   └── main/
│   │       ├── ets/                # ArkTS 源代码
│   │       │   ├── entryability/   # 应用能力
│   │       │   │   └── EntryAbility.ets
│   │       │   └── pages/          # 页面
│   │       │       └── Index.ets
│   │       ├── resources/          # 资源文件
│   │       │   └── base/
│   │       │       ├── element/    # 元素资源
│   │       │       └── profile/    # 配置文件
│   │       └── module.json5        # 模块配置
│   ├── libs/                       # 本地库
│   │   ├── arm64-v8a/             # ARM64 架构库
│   │   │   └── libcomposeApp.so   # Kotlin Native 编译产物
│   │   └── libcomposeApp_api.h    # C API 头文件
│   ├── build-profile.json5        # 模块构建配置
│   ├── hvigorfile.ts              # 模块 Hvigor 构建脚本
│   └── oh-package.json5
├── hvigor/                         # Hvigor 构建系统
│   └── hvigor-config.json5        # Hvigor 配置
├── hvigorfile.ts                  # 项目 Hvigor 构建脚本
├── hvigorw                        # Hvigor Wrapper (Unix/macOS)
├── hvigorw.bat                    # Hvigor Wrapper (Windows)
├── build-profile.json5            # 项目构建配置
├── oh-package.json5               # 项目包配置
├── local.properties               # 本地配置（不提交到 Git）
└── .gitignore                     # Git 忽略文件
```

## 开发环境要求

- **DevEco Studio**: 5.1.0 或更高版本
- **HarmonyOS SDK**: API 12 或更高
- **系统要求**: HarmonyOS Next 5.0.0(12)+

## 构建步骤

### 1. 编译 Kotlin Native 库

在项目根目录执行：

```bash
./build_ohos.sh
```

这将：
- 编译 Kotlin Multiplatform 代码
- 生成 `libcomposeApp.so` 和 `libcomposeApp_api.h`
- 自动复制到 `ohosApp/entry/libs/` 目录

### 2. 在 DevEco Studio 中打开项目

1. 启动 **DevEco Studio 5.1.0 或更高版本**
2. 选择 `File` -> `Open`
3. 导航到 `ohosApp` 目录并选择打开
4. DevEco Studio 会自动识别 HarmonyOS 项目并同步依赖

**首次打开提示**：
- DevEco Studio 会下载 Hvigor 构建工具和依赖（需要联网）
- 确保已安装 Node.js（Hvigor 依赖）
- 等待项目同步完成后再进行开发

### 3. 配置原生库加载（待实现）

在 `EntryAbility.ets` 中，需要实现 FFI 或 N-API 来加载和调用 Kotlin Native 库：

```typescript
import nativeModule from 'libcomposeApp.so';

// 调用 Kotlin 函数
const success = nativeModule.KMP_Initialize();
if (success) {
  const greeting = nativeModule.KMP_GetGreeting();
  console.log(greeting);
}
```

**注意**: 当前示例代码中的 FFI 调用部分是伪代码，需要根据 HarmonyOS 的 FFI 规范实现。

### 4. 运行应用

1. 连接 HarmonyOS 设备或启动模拟器
2. 点击 DevEco Studio 的 `Run` 按钮
3. 选择目标设备并等待应用安装运行

## Kotlin Native API

Kotlin Native 库导出以下 C API（定义在 `libcomposeApp_api.h`）：

### KMP_Initialize

初始化 Kotlin Multiplatform 模块。

```c
bool KMP_Initialize();
```

**返回值**: 成功返回 `true`，失败返回 `false`

### KMP_GetGreeting

获取问候消息。

```c
const char* KMP_GetGreeting();
```

**返回值**: 问候消息字符串

### KMP_GetPlatformName

获取平台名称。

```c
const char* KMP_GetPlatformName();
```

**返回值**: 平台名称字符串（如 "HarmonyOS (ARM64)"）

## 集成 FFI（待实现）

HarmonyOS 应用需要通过 FFI (Foreign Function Interface) 来调用 Kotlin Native 库。具体实现步骤：

1. **创建 FFI 包装模块**: 在 `entry` 模块中创建 FFI 桥接代码
2. **声明原生函数**: 使用 `@ohos.ffi` 或 N-API 声明从 `.so` 导入的函数
3. **加载动态库**: 在应用启动时加载 `libcomposeApp.so`
4. **调用 Kotlin 函数**: 通过 FFI 接口调用 Kotlin 导出的函数

参考文档：
- [HarmonyOS FFI 开发指南](https://developer.harmonyos.com/cn/docs/documentation/doc-guides-V3/ffi-napi-guidelines-0000001493903956-V3)

## 故障排除

### 找不到 libcomposeApp.so

确保已执行 `./build_ohos.sh` 脚本，并检查 `ohosApp/entry/libs/arm64-v8a/` 目录。

### 库加载失败

1. 检查库文件架构是否匹配设备（ARM64）
2. 确认库文件权限正确
3. 查看 DevEco Studio 的日志输出

### 编译错误

1. 确认 DevEco Studio 版本 ≥ 5.1.0
2. 确认 HarmonyOS SDK API 版本 ≥ 12
3. 清理并重新构建项目

## 下一步工作

1. ✅ 创建基础 HarmonyOS 应用结构
2. ⏳ 实现 FFI 桥接代码
3. ⏳ 集成 Kotlin Native 库调用
4. ⏳ 添加更多示例功能
5. ⏳ 完善错误处理和日志

## 许可证

Apache 2.0
