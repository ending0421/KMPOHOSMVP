# 为 Kotlin Native 添加 HarmonyOS 目标分析报告

## 1. 执行摘要

本文档分析了为 Kotlin Native 编译器添加 HarmonyOS 目标支持的实现方案，基于对以下项目的研究：

- **zxystd/Kotlin-OHOS** - 社区开源实现
- **Tencent-TDS/ovCompose** - 腾讯视频团队的闭源实现
- **Tencent-TDS/KuiklyUI** - 基于 KMP 的跨平台 UI 框架

### 核心发现

1. **两种主要实现路径**：
   - 社区方案（zxystd）：开源，基于预编译工具链
   - 腾讯方案（KBA系列）：闭源，自定义 Kotlin 编译器版本

2. **目标名称**: `ohosArm64` 或 `harmonyOSArm64`

3. **LLVM 兼容性**: HarmonyOS 使用 LLVM 15，Kotlin 2.1.0+ 使用 LLVM 16，兼容性已解决

## 2. 技术架构对比

### 2.1 当前项目（C++ Bridge 方案）❌

```
Kotlin 代码 → C++ Bridge → NAPI → ArkTS
```

**问题**：
- 这是应用层的变通方案，非编译器级支持
- 无法在 Gradle 中使用 `ohosArm64()` 目标
- Kotlin 代码不能直接编译为 HarmonyOS 原生代码

### 2.2 目标方案（Kotlin Native 目标）✅

```
Kotlin 代码 → Kotlin Native 编译器（ohosArm64 后端）→ HarmonyOS 原生 .so 库
```

**优势**：
- 编译器级原生支持
- 在 Gradle 中声明式配置：`ohosArm64 { }`
- Kotlin 代码直接编译到 HarmonyOS ARM64 架构
- 与 iOS、Android 等平台一致的开发体验

## 3. 实现方案分析

### 3.1 zxystd/Kotlin-OHOS 方案

#### 项目概述
- **仓库**: https://github.com/zxystd/Kotlin-OHOS
- **方式**: 预编译工具链分发
- **目标名称**: `harmonyOSArm64`
- **开源**: ✅

#### 核心组件

修改了三个关键 Kotlin 工具：
1. **konan-cli** - Kotlin Native 编译器
2. **kotlin-compiler** - 基础编译器
3. **kotlin-gradle-plugin** - 构建系统集成

#### 依赖库

预编译并捆绑了以下库：
- Kotlin 标准库
- kotlinx.coroutines
- kotlinx.serialization
- 平台特定绑定（POSIX、NAPI、zlib）

#### 构建流程

```bash
./gradlew shared:linkHarmonyOSArm64
```

**输出**：
- `.so` 共享库文件
- `.h` 头文件

**集成**: 通过 NAPI 调用集成到 HarmonyOS 应用

#### 限制

- 仅支持 Apple Silicon Mac + HarmonyOS Beta1
- 不支持 x86 和 Windows/Linux 构建主机

### 3.2 Tencent ovCompose/KuiklyUI 方案

#### 项目概述
- **仓库**: https://github.com/Tencent-TDS/ovCompose-multiplatform-core
- **组织**: 腾讯在线视频团队（Oteam）
- **目标名称**: `ohosArm64`
- **开源**: ❌ 编译器部分闭源

#### 自定义 Kotlin 版本

使用带 "KBA" 后缀的自定义版本：
- **Kotlin 版本**: `2.0.21-KBA-005`
- **Compose 插件**: `1.6.1-KBA-002`

这表明腾讯维护了自己的 Kotlin 编译器分支。

#### 构建配置

```kotlin
// build.gradle.kts
kotlin {
    ohosArm64 {
        binaries {
            sharedLib {
                baseName = "kn"
            }
        }
    }
}
```

#### 构建任务

```bash
./gradlew :library:linkDebugSharedOhosArm64
./gradlew :library:linkReleaseSharedOhosArm64
```

**输出位置**: `build/bin/ohosArm64/`

**产物**:
- `libkn.so`
- `libkn_api.h`

#### 源代码集

```
src/
  commonMain/      # 共享 Kotlin 代码
  androidMain/     # Android 特定代码
  iosMain/         # iOS 特定代码
  ohosArm64Main/   # HarmonyOS 特定代码
```

#### FFI/NAPI 集成

使用 `@CName` 注解暴露函数给 ArkTS：

```kotlin
// ohosArm64Main/kotlin/Platform.ohos.kt
@CName("createHelloArkUIViewController")
fun createHelloArkUIViewController(): ArkUIViewController {
    return ArkUIViewController()
}
```

#### HarmonyOS UI 层

ovCompose 包含 `ui-arkui` 模块：
- 使用 DevEco Studio 编译
- 包含 C++ 代码（通过 CMake + Ninja 构建）
- 产出 `.har` (HarmonyOS Archive) 文件

## 4. Kotlin Native 目标添加流程

基于对现有实现的分析，添加新目标需要以下步骤：

### 4.1 KonanTarget 扩展

#### 文件位置
```
kotlin/native/utils/src/org/jetbrains/kotlin/konan/target/KonanTarget.kt
```

#### 当前结构

```kotlin
enum class Family(
    val exeSuffix: String,
    val dynamicPrefix: String,
    val dynamicSuffix: String,
    val staticPrefix: String,
    val staticSuffix: String
) {
    OSX("kexe", "lib", "dylib", "lib", "a"),
    IOS("kexe", "lib", "dylib", "lib", "a"),
    LINUX("kexe", "lib", "so", "lib", "a"),
    ANDROID("so", "lib", "so", "lib", "a"),
    // ...需要添加 OHOS
}

enum class Architecture(val bitness: Int) {
    ARM64(64),  // ✅ 已存在，可复用
    // ...
}

sealed class KonanTarget {
    // 需要添加新目标对象
    object OHOS_ARM64 : KonanTarget()
}
```

#### 需要的修改

1. **添加 Family.OHOS**:
```kotlin
OHOS("kexe", "lib", "so", "lib", "a"),  // 与 LINUX/ANDROID 类似
```

2. **添加目标对象**:
```kotlin
object OHOS_ARM64 : KonanTarget()
```

3. **配置目标属性**:
```kotlin
val KonanTarget.family: Family
    get() = when (this) {
        // ...
        OHOS_ARM64 -> Family.OHOS
    }

val KonanTarget.architecture: Architecture
    get() = when (this) {
        // ...
        OHOS_ARM64 -> Architecture.ARM64
    }
```

### 4.2 HostManager 配置

#### 文件位置
```
kotlin/native/utils/src/org/jetbrains/kotlin/konan/target/HostManager.kt
```

#### 需要的修改

添加到 `enabledRegularByHost` 映射：

```kotlin
val enabledRegularByHost = mapOf(
    KonanTarget.MACOS_X64 to setOf(
        // ...
        KonanTarget.OHOS_ARM64  // 允许在 macOS 上构建 HarmonyOS 目标
    ),
    // ...
)
```

### 4.3 LLVM 工具链配置

#### 关键文件
```
kotlin/konan/utils/src/org/jetbrains/kotlin/konan/target/Configurables.kt
```

#### 需要配置的内容

1. **工具链路径**: HarmonyOS NDK 位置
2. **系统根**: sysroot 目录
3. **目标三元组**: `aarch64-unknown-linux-ohos`
4. **链接器标志**: 特定于 HarmonyOS 的链接器选项
5. **依赖库**: `libace_napi.z.so`, `libhilog_ndk.z.so` 等

### 4.4 平台库 (Platform Libraries)

#### konan.properties

需要创建 `konan/konan.properties` 中的平台定义：

```properties
# HarmonyOS ARM64 Target
targetSysRoot.ohos_arm64 = <HarmonyOS NDK path>/sysroot
targetToolchain.ohos_arm64 = <HarmonyOS NDK path>/toolchains/llvm
llvmHome.ohos_arm64 = <LLVM 15+ path>

# Dependencies
dependencies.ohos_arm64 = \
    libace_napi.z.so \
    libhilog_ndk.z.so

# Linker flags
linkerKonanFlags.ohos_arm64 = \
    -llog \
    -lc++
```

### 4.5 Cinterop 实现

#### 目的
允许 Kotlin 代码调用 HarmonyOS 原生 API (NAPI、ArkUI 等)

#### 实现步骤

1. **创建 .def 文件**:
```
// napi.def
headers = napi/native_api.h
headerFilter = napi/*
package = platform.ohos.napi

compilerOpts = -I<HarmonyOS NDK>/include
linkerOpts = -L<HarmonyOS NDK>/lib -lace_napi
```

2. **添加到 cinterop 配置**:
```kotlin
ohosArm64 {
    compilations.getByName("main") {
        cinterops {
            val napi by creating {
                defFile(project.file("src/nativeInterop/cinterop/napi.def"))
            }
        }
    }
}
```

### 4.6 Gradle 插件支持

#### 文件位置
```
kotlin-native-gradle-plugin/src/main/kotlin/org/jetbrains/kotlin/gradle/plugin/mpp/KotlinNativeTarget.kt
```

#### 需要的修改

1. **添加预设函数**:
```kotlin
fun KotlinMultiplatformExtension.ohosArm64(
    name: String = "ohosArm64",
    configure: KotlinNativeTarget.() -> Unit = {}
): KotlinNativeTarget = ...
```

2. **支持目标选择器**:
```kotlin
kotlin {
    ohosArm64()  // ✅ 用户可以这样声明
}
```

## 5. MVP 实现计划

### 5.1 最小可行方案

由于腾讯的 KBA 版本是闭源的，我们推荐基于 **zxystd/Kotlin-OHOS** 的开源方案进行扩展和文档化。

### 5.2 实现路径

#### 选项 A：使用现有预编译工具链（快速原型）

**优点**：
- 无需修改 Kotlin 编译器源码
- 快速验证概念
- 适合 MVP 演示

**缺点**：
- 不是真正的编译器级集成
- 依赖第三方预编译工具链
- 版本升级困难

**步骤**：
1. Fork `zxystd/Kotlin-OHOS`
2. 更新到最新 Kotlin 版本（2.1.0+）
3. 添加详细文档
4. 创建示例项目
5. 发布到 Maven Central

#### 选项 B：Fork Kotlin 编译器（真正的编译器支持）

**优点**：
- 真正的编译器级支持
- 完全控制实现
- 可贡献回上游

**缺点**：
- 工作量大
- 需要深入理解 Kotlin Native 内部机制
- 需要持续维护

**步骤**：
1. Fork JetBrains/kotlin
2. 按照 4.1-4.6 实现所有修改
3. 创建自定义 Kotlin 分发版
4. 发布 Gradle 插件
5. 维护文档和示例

### 5.3 推荐方案（混合）

1. **短期（1-2个月）**: 使用选项 A 创建 MVP
   - Fork zxystd/Kotlin-OHOS
   - 更新文档
   - 创建完整示例项目
   - 发布到 GitHub + Maven

2. **中期（3-6个月）**: 转向选项 B
   - Fork Kotlin 编译器
   - 实现 KonanTarget 扩展
   - 贡献回 JetBrains（如果可能）

3. **长期**: 推动官方支持
   - 与 JetBrains 社区合作
   - 跟踪 Issue #4155: https://github.com/JetBrains/compose-multiplatform/issues/4155

## 6. 关键技术挑战

### 6.1 LLVM 兼容性

**问题**: HarmonyOS 使用 LLVM 15
**解决**: Kotlin 2.1.0+ 使用 LLVM 16，向后兼容

### 6.2 系统库依赖

**问题**: HarmonyOS 特有的系统库（libace_napi.z.so等）
**解决**: 通过 cinterop + linkerOpts 配置

### 6.3 ABI 兼容性

**问题**: Kotlin/Native 和 HarmonyOS NAPI 的 ABI 对齐
**解决**: 使用 `@CName` 注解确保符号名称匹配

### 6.4 调试支持

**问题**: DevEco Studio 不原生支持 Kotlin
**解决**:
- 生成 DWARF 调试信息
- 使用 LLDB 远程调试
- 日志输出（hilog）

## 7. 参考资料

### 开源项目
- [zxystd/Kotlin-OHOS](https://github.com/zxystd/Kotlin-OHOS) - 社区 Kotlin Native HarmonyOS 支持
- [Tencent-TDS/ovCompose-sample](https://github.com/Tencent-TDS/ovCompose-sample) - 腾讯 ovCompose 示例
- [Tencent-TDS/KuiklyUI](https://github.com/Tencent-TDS/KuiklyUI) - 腾讯跨平台 UI 框架
- [JetBrains/kotlin-native-shared](https://github.com/JetBrains/kotlin-native-shared/blob/master/src/main/kotlin/org/jetbrains/kotlin/konan/target/KonanTarget.kt) - KonanTarget 源码

### 官方文档
- [Kotlin Multiplatform Compatibility](https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html)
- [HarmonyOS App Development](https://developer.harmonyos.com/en/)

### 社区讨论
- [Feature Request: HarmonyOS support #4155](https://github.com/JetBrains/compose-multiplatform/issues/4155)
- [KMP模块鸿蒙Kotlin/Native适配 #346](https://github.com/Tencent-TDS/KuiklyUI/issues/346)

### 技术文章
- [HarmonyOS 5 Cross-Platform Development Solutions](https://dev.to/georgegcs/harmonyos-5-detailed-explanation-of-harmonyos-cross-platform-development-solutions-part-1-30pn)

## 8. 下一步行动

### 8.1 立即行动

1. ✅ **分析完成**: 理解实现路径
2. ⏭️ **选择方案**: 决定采用选项 A 还是 B
3. ⏭️ **Fork 仓库**: 基于选定方案 fork 相应仓库
4. ⏭️ **创建 MVP**: 实现基础功能
5. ⏭️ **文档编写**: 完整的实现指南

### 8.2 文档交付物

- ✅ 本分析报告
- ⏭️ MVP 实现指南
- ⏭️ API 参考文档
- ⏭️ 示例项目
- ⏭️ GitHub 仓库（包含 CI/CD）

### 8.3 示例项目结构

```
kotlin-native-harmonyos/
├── README.md
├── docs/
│   ├── 01-analysis.md           # 本文档
│   ├── 02-implementation-guide.md
│   ├── 03-api-reference.md
│   └── 04-troubleshooting.md
├── kotlin-compiler-fork/        # 选项 B：编译器 fork
│   └── ...
├── prebuilt-toolchain/          # 选项 A：预编译工具链
│   └── ...
├── samples/
│   ├── hello-world/
│   ├── compose-multiplatform/
│   └── napi-integration/
└── gradle-plugin/               # 自定义 Gradle 插件
    └── ...
```

## 9. 成功标准

MVP 成功的标志：

1. ✅ **可编译**: Kotlin 代码可以编译到 `ohosArm64` 目标
2. ✅ **可运行**: 生成的 .so 文件可以在 HarmonyOS 设备上加载和执行
3. ✅ **可配置**: 在 Gradle 中声明式配置 `ohosArm64 { }`
4. ✅ **可互操作**: 通过 NAPI 与 ArkTS 代码交互
5. ✅ **有文档**: 完整的实现和使用文档
6. ✅ **可复现**: 其他开发者可以按照文档重现结果

## 10. 结论

为 Kotlin Native 添加 HarmonyOS 目标支持是可行的，社区已有两种实现路径：

1. **zxystd 方案**: 开源，基于预编译工具链，适合快速 MVP
2. **腾讯 KBA 方案**: 闭源，完整编译器集成，生产级质量

推荐采用**混合策略**：
- 短期使用 zxystd 方案快速验证
- 中期 fork Kotlin 编译器实现完整支持
- 长期推动 JetBrains 官方支持

关键技术点已明确，实现路径清晰，可以开始 MVP 开发。
