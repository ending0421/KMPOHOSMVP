# KMP HarmonyOS MVP

一个研究并实现 Kotlin Multiplatform 对 HarmonyOS 平台支持的完整项目，包含两种实现方案的对比分析和 MVP 实施指南。

## 项目概述

本项目包含两个核心部分：

### 1. 技术研究与分析
通过深入研究现有的 HarmonyOS Kotlin Native 实现方案（zxystd/Kotlin-OHOS 和 Tencent ovCompose），系统化地梳理出**为 Kotlin Native 添加新目标平台的完整工作流程**，提供从编译器级支持到应用层集成的全方位指南。

### 2. 实践验证（C++ Bridge MVP）
基于对腾讯 TDS 团队 [KuiklyUI](https://github.com/Tencent-TDS/KuiklyUI) 框架的分析，实现了一个使用 C++ Bridge 的应用层方案，作为快速验证的 MVP。

### 核心价值

- ✅ **深度技术分析**：对比两种主流实现方案，识别核心技术要点
- ✅ **可复用流程**：梳理出的流程不仅适用于 HarmonyOS，可用于添加任何新的 Kotlin Native 目标
- ✅ **完整实施指南**：从分析到实现的 4 周 MVP 计划
- ✅ **实践验证**：包含可运行的示例代码和完整应用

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
├── docs/                    # 文档（5000+ 行）
│   ├── 01-KuiklyUI分析报告.md        # KuiklyUI 技术分析
│   ├── 02-实现说明文档.md            # C++ Bridge 实现说明
│   ├── 03-项目评估与对比分析.md      # 技术方案对比
│   ├── 04-FFI集成实现指南.md         # FFI/NAPI 集成
│   ├── 05-FFI集成完成总结.md         # FFI 实现总结
│   ├── 06-为Kotlin_Native添加HarmonyOS目标分析报告.md  # ⭐ 核心分析报告
│   └── 07-MVP实现指南.md             # ⭐ 4周 MVP 实施计划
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

## ⭐ Kotlin Native 目标支持研究

### 核心研究成果

本项目的重要贡献是系统化地研究了**如何为 Kotlin Native 添加新的目标平台支持**。通过分析现有实现，我们梳理出两种主要路径：

#### 方案对比

| 特性 | zxystd/Kotlin-OHOS（社区） | Tencent KBA（腾讯） | 本项目 C++ Bridge |
|------|---------------------------|---------------------|-------------------|
| 实现方式 | 预编译工具链 | 编译器分支 | C++ 桥接层 |
| 开源性 | ✅ 开源 | ❌ 闭源 | ✅ 开源 |
| 编译器级支持 | ✅ 是 | ✅ 是 | ❌ 否 |
| 实现难度 | ⭐⭐⭐ 中高 | ⭐⭐⭐⭐⭐ 极高 | ⭐⭐ 中等 |
| MVP 时间 | 2-4 周 | 3-6 个月 | 1-2 周 |
| Gradle 集成 | `ohosArm64()` | `ohosArm64()` | 手动配置 |

### 关键技术要点

为 Kotlin Native 添加新目标需要：

1. **KonanTarget 扩展** (`KonanTarget.kt`)
   - 添加新的目标枚举（如 `OHOS_ARM64`）
   - 定义 Family（如 `OHOS`）
   - 配置 Architecture（可复用 `ARM64`）

2. **HostManager 配置**
   - 声明哪些构建主机可以编译该目标
   - 配置交叉编译支持

3. **LLVM 工具链**
   - 配置目标三元组（如 `aarch64-unknown-linux-ohos`）
   - 设置系统根路径（sysroot）
   - 配置链接器标志和系统库

4. **Cinterop 实现**
   - 创建 `.def` 文件绑定平台 API
   - 配置 NAPI、ArkUI 等系统库

5. **Gradle 插件**
   - 添加 `ohosArm64()` DSL 扩展
   - 实现编译和链接任务

### 推荐实施路径

根据分析报告，我们推荐：

- **短期（MVP）**: 使用 zxystd 方案或本项目的 C++ Bridge 方案
- **中期**: Fork Kotlin 编译器，实现完整的 KonanTarget 支持
- **长期**: 推动 JetBrains 官方支持

详细内容请阅读：
- ⭐ **[06-为Kotlin_Native添加HarmonyOS目标分析报告.md](docs/06-为Kotlin_Native添加HarmonyOS目标分析报告.md)** - 完整技术分析
- ⭐ **[07-MVP实现指南.md](docs/07-MVP实现指南.md)** - 4周实施计划

## 文档

### 核心研究文档（必读）

#### [06-为Kotlin_Native添加HarmonyOS目标分析报告.md](docs/06-为Kotlin_Native添加HarmonyOS目标分析报告.md)

**内容**：
- ✅ 两种实现方案的深度对比（zxystd vs Tencent）
- ✅ Kotlin Native 编译器架构分析
- ✅ KonanTarget 扩展的 6 个核心步骤详解
- ✅ LLVM 工具链配置要点
- ✅ Cinterop 实现指南
- ✅ 技术挑战和解决方案

**适合**：想要深入理解 Kotlin Native 目标支持原理的开发者

#### [07-MVP实现指南.md](docs/07-MVP实现指南.md)

**内容**：
- ✅ 完整的 4 周 MVP 实施计划
- ✅ Gradle 插件完整代码示例
- ✅ Hello World 示例项目
- ✅ CI/CD 配置（GitHub Actions）
- ✅ Maven Central 发布流程
- ✅ 验收标准和时间线

**适合**：想要动手实现 Kotlin Native HarmonyOS 支持的开发者

### C++ Bridge 实现文档

#### [01-KuiklyUI分析报告.md](docs/01-KuiklyUI分析报告.md)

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

### Kotlin Native HarmonyOS 实现
- [zxystd/Kotlin-OHOS](https://github.com/zxystd/Kotlin-OHOS) - 社区开源的 Kotlin Native HarmonyOS 支持
- [Tencent-TDS/ovCompose-sample](https://github.com/Tencent-TDS/ovCompose-sample) - 腾讯 ovCompose 示例项目
- [Tencent-TDS/KuiklyUI](https://github.com/Tencent-TDS/KuiklyUI) - 腾讯跨平台 UI 框架

### 官方文档
- [Kotlin Multiplatform](https://kotlinlang.org/docs/multiplatform.html)
- [Kotlin Native](https://kotlinlang.org/docs/native-overview.html)
- [Kotlin C Interop](https://kotlinlang.org/docs/native-c-interop.html)
- [HarmonyOS 开发文档](https://developer.harmonyos.com)

### 社区讨论
- [Feature Request: HarmonyOS support #4155](https://github.com/JetBrains/compose-multiplatform/issues/4155)
- [KMP模块鸿蒙Kotlin/Native适配 #346](https://github.com/Tencent-TDS/KuiklyUI/issues/346)

### Kotlin 编译器源码
- [JetBrains/kotlin](https://github.com/JetBrains/kotlin) - Kotlin 编译器主仓库
- [KonanTarget.kt](https://github.com/JetBrains/kotlin-native-shared/blob/master/src/main/kotlin/org/jetbrains/kotlin/konan/target/KonanTarget.kt) - 目标平台定义

## 许可证

Apache License 2.0

---

**最后更新**: 2025-12-24
**项目状态**: MVP 完成，可用于学习和原型验证