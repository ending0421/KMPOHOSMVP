# Kotlin Native HarmonyOS 目标 MVP 实现指南

## 1. MVP 概述

### 1.1 目标

创建一个最小可行产品（MVP），实现 Kotlin Native 对 HarmonyOS ARM64 目标的支持，允许开发者：

```kotlin
// build.gradle.kts
kotlin {
    ohosArm64() {
        binaries {
            sharedLib {
                baseName = "myapp"
            }
        }
    }
}
```

### 1.2 交付物

1. ✅ 可工作的 Kotlin Native HarmonyOS 编译工具链
2. ✅ 示例项目（Hello World + NAPI 集成）
3. ✅ 完整文档
4. ✅ GitHub 仓库（包含 CI/CD）

### 1.3 技术栈

- **Kotlin Native**: 1.9.x / 2.0.x
- **HarmonyOS SDK**: API 12+
- **LLVM**: 15+
- **构建系统**: Gradle 8.x
- **目标架构**: ARM64

## 2. 实现方案选择

根据分析报告，我们选择**方案 A（增强版）**：

### 为什么选择方案 A？

| 特性      | 方案 A（预编译工具链）  | 方案 B（Fork 编译器）     |
|---------|---------------|--------------------|
| 实现难度    | ⭐⭐ 中等         | ⭐⭐⭐⭐⭐ 极高           |
| 开发时间    | 2-4 周         | 3-6 个月             |
| 可维护性    | ⭐⭐⭐ 中等        | ⭐⭐ 困难              |
| MVP 适配度 | ✅ 完美          | ❌ 过度工程             |
| 社区贡献    | ✅ 有 zxystd 基础 | ⚠️ 需要 JetBrains 接受 |

### 方案 A 增强版内容

基于 `zxystd/Kotlin-OHOS`，增加：
1. 更新到 Kotlin 2.1.0+
2. 完整的英文 + 中文文档
3. 多个示例项目
4. 自动化构建脚本
5. Maven Central 发布

## 3. 实现步骤

### 3.1 环境准备

#### 必需工具

1. **macOS**: 建议 Apple Silicon (M1/M2/M3)
2. **HarmonyOS SDK**:
   ```bash
   # 下载 DevEco Studio
   https://developer.harmonyos.com/cn/develop/deveco-studio

   # SDK 路径（安装后）
   ~/Library/Huawei/Sdk
   ```

3. **Gradle**: 8.5+
4. **JDK**: 17+
5. **Git**: 最新版本

#### 可选工具

1. **LLVM**: 如需自定义工具链
2. **CMake + Ninja**: C++ 桥接构建
3. **IntelliJ IDEA**: Kotlin 开发

### 3.2 Fork 和克隆

```bash
# 1. Fork 仓库
# 访问 https://github.com/zxystd/Kotlin-OHOS
# 点击 Fork 按钮

# 2. 克隆到本地
git clone https://github.com/<your-username>/Kotlin-OHOS kotlin-native-harmonyos
cd kotlin-native-harmonyos

# 3. 添加上游源
git remote add upstream https://github.com/zxystd/Kotlin-OHOS
```

### 3.3 项目结构调整

创建清晰的项目结构：

```
kotlin-native-harmonyos/
├── README.md                    # 主说明文档
├── README_zh.md                 # 中文说明文档
├── LICENSE
├── .github/
│   └── workflows/
│       ├── build.yml            # CI 构建
│       └── publish.yml          # 发布流程
├── docs/
│   ├── 01-getting-started.md    # 快速开始
│   ├── 02-api-reference.md      # API 参考
│   ├── 03-advanced-usage.md     # 高级用法
│   └── 04-troubleshooting.md    # 故障排查
├── toolchain/
│   ├── kotlin-native-prebuilt/  # 预编译 Kotlin Native
│   │   ├── bin/
│   │   ├── lib/
│   │   └── konan/
│   ├── gradle-plugin/           # Gradle 插件
│   │   └── src/
│   └── scripts/
│       ├── setup.sh             # 环境设置
│       └── publish.sh           # 发布脚本
├── samples/
│   ├── 01-hello-world/          # Hello World 示例
│   ├── 02-napi-integration/     # NAPI 集成示例
│   └── 03-compose-multiplatform/ # Compose 示例
└── tests/
    └── integration/             # 集成测试
```

### 3.4 核心实现：Gradle 插件

#### 插件源码结构

```
gradle-plugin/
├── build.gradle.kts
├── src/main/kotlin/
│   └── com/harmonyos/kotlin/
│       ├── HarmonyOsPlugin.kt           # 主插件
│       ├── HarmonyOsExtension.kt        # DSL 扩展
│       ├── HarmonyOsTarget.kt           # 目标配置
│       └── tasks/
│           ├── LinkOhosTask.kt          # 链接任务
│           └── CompileOhosTask.kt       # 编译任务
└── src/main/resources/
    └── META-INF/
        └── gradle-plugins/
            └── com.harmonyos.kotlin.properties
```

#### 核心代码示例

**HarmonyOsPlugin.kt**:

```kotlin
package com.harmonyos.kotlin

import org.gradle.api.Plugin
import org.gradle.api.Project
import org.jetbrains.kotlin.gradle.dsl.KotlinMultiplatformExtension
import org.jetbrains.kotlin.gradle.plugin.mpp.KotlinNativeTarget

class HarmonyOsPlugin : Plugin<Project> {
    override fun apply(project: Project) {
        project.plugins.apply("org.jetbrains.kotlin.multiplatform")

        val kotlin = project.extensions.getByType(KotlinMultiplatformExtension::class.java)

        // 添加 ohosArm64 目标支持
        kotlin.extensions.extraProperties.set("ohosArm64Enabled", true)

        // 注册自定义目标
        project.afterEvaluate {
            registerOhosArm64Target(kotlin, project)
        }
    }

    private fun registerOhosArm64Target(
        kotlin: KotlinMultiplatformExtension,
        project: Project
    ) {
        // 使用 linuxArm64 作为基础，重新配置为 HarmonyOS
        val target = kotlin.linuxArm64("ohosArm64") {
            // 自定义配置
        }

        configureOhosCompilation(target, project)
    }

    private fun configureOhosCompilation(
        target: KotlinNativeTarget,
        project: Project
    ) {
        // 配置编译器参数
        target.compilations.all {
            kotlinOptions {
                freeCompilerArgs += listOf(
                    "-Xoverride-konan-properties=target=linuxArm64",
                    "-Xallocator=custom",
                    "-opt"
                )
            }
        }

        // 配置链接器
        target.binaries.all {
            linkerOpts(
                "-L${getOhosNdkPath(project)}/lib",
                "-lace_napi",
                "-lhilog_ndk"
            )
        }
    }

    private fun getOhosNdkPath(project: Project): String {
        val sdkDir = project.findProperty("harmonyos.sdk.dir") as? String
            ?: System.getenv("OHOS_SDK_HOME")
            ?: "${System.getProperty("user.home")}/Library/Huawei/Sdk"

        return "$sdkDir/openharmony/9/native"
    }
}
```

**DSL 扩展函数**:

```kotlin
// HarmonyOsExtension.kt
fun KotlinMultiplatformExtension.ohosArm64(
    name: String = "ohosArm64",
    configure: KotlinNativeTarget.() -> Unit = {}
): KotlinNativeTarget {
    return linuxArm64(name) {
        configure()

        // 强制使用 HarmonyOS 配置
        compilations.all {
            cinterops {
                val napi by creating {
                    defFile(project.file("src/nativeInterop/cinterop/napi.def"))
                }
            }
        }
    }
}
```

### 3.5 示例项目 1：Hello World

#### 项目结构

```
samples/01-hello-world/
├── build.gradle.kts
├── settings.gradle.kts
├── shared/
│   ├── build.gradle.kts
│   └── src/
│       ├── commonMain/kotlin/
│       │   └── Greeting.kt
│       ├── ohosArm64Main/kotlin/
│       │   └── Platform.ohos.kt
│       └── nativeInterop/cinterop/
│           └── napi.def
└── ohosApp/
    └── entry/
        ├── src/main/ets/
        │   └── entryability/
        │       └── EntryAbility.ets
        └── libs/
            └── arm64-v8a/
                ├── libshared.so
                └── libshared_api.h
```

#### 共享模块代码

**shared/build.gradle.kts**:

```kotlin
plugins {
    kotlin("multiplatform")
    id("com.harmonyos.kotlin") version "1.0.0"
}

kotlin {
    // 使用自定义插件添加的 ohosArm64 目标
    ohosArm64 {
        binaries {
            sharedLib {
                baseName = "shared"
            }
        }
    }

    sourceSets {
        val commonMain by getting {
            dependencies {
                implementation(kotlin("stdlib"))
            }
        }

        val ohosArm64Main by getting {
            dependencies {
                // HarmonyOS 特定依赖
            }
        }
    }
}
```

**Greeting.kt** (commonMain):

```kotlin
package com.example.hello

expect class Platform() {
    val name: String
}

class Greeting {
    private val platform = Platform()

    fun greet(): String {
        return "Hello from ${platform.name}!"
    }
}
```

**Platform.ohos.kt** (ohosArm64Main):

```kotlin
package com.example.hello

actual class Platform {
    actual val name: String = "HarmonyOS via Kotlin Native"
}

// NAPI 导出函数
@CName("createGreeting")
fun createGreeting(): String {
    return Greeting().greet()
}
```

#### NAPI 定义

**napi.def**:

```
headers = napi/native_api.h
headerFilter = napi/**

package = platform.ohos.napi

compilerOpts.osx = -I/Users/<user>/Library/Huawei/Sdk/openharmony/9/native/sysroot/usr/include
linkerOpts.osx = -L/Users/<user>/Library/Huawei/Sdk/openharmony/9/native/sysroot/usr/lib/aarch64-linux-ohos
```

#### HarmonyOS 应用集成

**EntryAbility.ets**:

```typescript
import hilog from '@ohos.hilog';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'KmpHello', 'Ability onCreate');

    // 加载 Kotlin Native 库
    try {
      const result = requireNapi('libshared.so').createGreeting();
      hilog.info(0x0000, 'KmpHello', `Greeting: ${result}`);
    } catch (e) {
      hilog.error(0x0000, 'KmpHello', `Error: ${e}`);
    }
  }
}
```

### 3.6 构建和测试

#### 构建步骤

```bash
# 1. 构建共享库
cd samples/01-hello-world/shared
./gradlew linkDebugSharedOhosArm64

# 2. 输出位置
# build/bin/ohosArm64/debugShared/libshared.so
# build/bin/ohosArm64/debugShared/libshared_api.h

# 3. 复制到 HarmonyOS 项目
cp build/bin/ohosArm64/debugShared/libshared.so \
   ../ohosApp/entry/libs/arm64-v8a/
cp build/bin/ohosArm64/debugShared/libshared_api.h \
   ../ohosApp/entry/libs/
```

#### 在 DevEco Studio 中运行

1. 打开 `samples/01-hello-world/ohosApp`
2. 连接 HarmonyOS 设备或启动模拟器
3. 点击 Run 按钮
4. 检查日志输出：`Greeting: Hello from HarmonyOS via Kotlin Native!`

### 3.7 CI/CD 配置

#### GitHub Actions 工作流

**.github/workflows/build.yml**:

```yaml
name: Build and Test

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: macos-latest

    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Setup JDK 17
      uses: actions/setup-java@v4
      with:
        java-version: '17'
        distribution: 'temurin'

    - name: Cache Gradle packages
      uses: actions/cache@v4
      with:
        path: |
          ~/.gradle/caches
          ~/.gradle/wrapper
        key: ${{ runner.os }}-gradle-${{ hashFiles('**/*.gradle*', '**/gradle-wrapper.properties') }}

    - name: Install HarmonyOS SDK
      run: |
        # 下载和安装 SDK 的脚本
        ./scripts/install-ohos-sdk.sh

    - name: Build Gradle Plugin
      run: |
        cd gradle-plugin
        ./gradlew build publishToMavenLocal

    - name: Build Samples
      run: |
        cd samples/01-hello-world/shared
        ./gradlew linkDebugSharedOhosArm64

    - name: Run Tests
      run: |
        cd tests/integration
        ./gradlew test

    - name: Upload artifacts
      uses: actions/upload-artifact@v4
      with:
        name: kotlin-native-harmonyos-libs
        path: |
          samples/*/shared/build/bin/ohosArm64/**/*.so
          samples/*/shared/build/bin/ohosArm64/**/*.h
```

## 4. 发布和分发

### 4.1 Maven Central 发布

#### 配置 build.gradle.kts

```kotlin
plugins {
    `maven-publish`
    signing
}

group = "com.harmonyos.kotlin"
version = "1.0.0"

publishing {
    publications {
        create<MavenPublication>("maven") {
            from(components["java"])

            pom {
                name.set("Kotlin Native HarmonyOS Plugin")
                description.set("Gradle plugin for Kotlin Native HarmonyOS target support")
                url.set("https://github.com/<your-username>/kotlin-native-harmonyos")

                licenses {
                    license {
                        name.set("Apache License 2.0")
                        url.set("https://www.apache.org/licenses/LICENSE-2.0")
                    }
                }

                developers {
                    developer {
                        id.set("<your-id>")
                        name.set("<your-name>")
                        email.set("<your-email>")
                    }
                }

                scm {
                    connection.set("scm:git:git://github.com/<your-username>/kotlin-native-harmonyos.git")
                    developerConnection.set("scm:git:ssh://github.com:<your-username>/kotlin-native-harmonyos.git")
                    url.set("https://github.com/<your-username>/kotlin-native-harmonyos")
                }
            }
        }
    }

    repositories {
        maven {
            name = "OSSRH"
            url = uri("https://s01.oss.sonatype.org/service/local/staging/deploy/maven2/")
            credentials {
                username = project.findProperty("ossrhUsername") as? String
                password = project.findProperty("ossrhPassword") as? String
            }
        }
    }
}

signing {
    sign(publishing.publications["maven"])
}
```

#### 发布步骤

```bash
# 1. 设置凭证
echo "ossrhUsername=<your-username>" >> ~/.gradle/gradle.properties
echo "ossrhPassword=<your-password>" >> ~/.gradle/gradle.properties

# 2. 构建和发布
./gradlew publishToSonatype closeAndReleaseSonatypeStagingRepository

# 3. 等待同步（约 2 小时）
```

### 4.2 GitHub Releases

创建自动化发布脚本：

```bash
#!/bin/bash
# scripts/create-release.sh

VERSION=$1
if [ -z "$VERSION" ]; then
    echo "Usage: ./create-release.sh <version>"
    exit 1
fi

# 创建 tag
git tag -a "v$VERSION" -m "Release version $VERSION"
git push origin "v$VERSION"

# 构建产物
./gradlew clean build

# 创建 Release
gh release create "v$VERSION" \
    --title "Kotlin Native HarmonyOS v$VERSION" \
    --notes "See CHANGELOG.md for details" \
    gradle-plugin/build/libs/*.jar \
    samples/*/shared/build/bin/ohosArm64/**/*.so
```

## 5. 文档编写

### 5.1 README.md 结构

```markdown
# Kotlin Native for HarmonyOS

[![Build Status](https://github.com/<user>/kotlin-native-harmonyos/workflows/Build%20and%20Test/badge.svg)](...)
[![Maven Central](https://img.shields.io/maven-central/v/com.harmonyos.kotlin/gradle-plugin)](...)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](...)

[English](README.md) | [中文](README_zh.md)

## Overview

Kotlin Native support for HarmonyOS, enabling Kotlin Multiplatform projects to target HarmonyOS ARM64 devices.

## Features

- ✅ Kotlin Native compilation to HarmonyOS ARM64
- ✅ NAPI integration for ArkTS interop
- ✅ Gradle plugin for easy configuration
- ✅ Sample projects and documentation

## Quick Start

### Installation

Add to your `build.gradle.kts`:

\`\`\`kotlin
plugins {
    kotlin("multiplatform") version "2.1.0"
    id("com.harmonyos.kotlin") version "1.0.0"
}

kotlin {
    ohosArm64 {
        binaries {
            sharedLib {
                baseName = "myapp"
            }
        }
    }
}
\`\`\`

### Build

\`\`\`bash
./gradlew linkDebugSharedOhosArm64
\`\`\`

### Integration

See [samples/01-hello-world](samples/01-hello-world) for complete example.

## Documentation

- [Getting Started](docs/01-getting-started.md)
- [API Reference](docs/02-api-reference.md)
- [Advanced Usage](docs/03-advanced-usage.md)
- [Troubleshooting](docs/04-troubleshooting.md)

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Apache License 2.0
```

### 5.2 中文文档

README_zh.md 提供完整中文版本。

## 6. 验收标准

MVP 完成的标志：

### 6.1 功能验收

- [ ] Gradle 插件可以正常安装
- [ ] `ohosArm64` 目标可以声明和配置
- [ ] Kotlin 代码可以编译到 .so 文件
- [ ] .so 文件可以在 HarmonyOS 应用中加载
- [ ] NAPI 函数可以从 ArkTS 调用
- [ ] 示例项目可以正常运行

### 6.2 文档验收

- [ ] README 完整且清晰
- [ ] 快速开始指南可以跟随操作
- [ ] API 参考文档完整
- [ ] 至少 2 个示例项目可运行

### 6.3 发布验收

- [ ] CI/CD 流程正常运行
- [ ] 可以发布到 Maven Central
- [ ] GitHub Releases 包含所有产物
- [ ] 版本号遵循语义化版本

## 7. 时间线

| 周数 | 任务 | 交付物 |
|------|------|--------|
| 第1周 | 环境搭建 + Fork 仓库 | 基础项目结构 |
| 第2周 | Gradle 插件开发 | 可用的插件 |
| 第3周 | 示例项目 + 测试 | 2个示例 + 集成测试 |
| 第4周 | 文档编写 + 发布 | 完整文档 + Maven 发布 |

## 8. 后续计划

MVP 完成后的扩展方向：

1. **更多示例**：
   - Compose Multiplatform 集成
   - kotlinx.coroutines 使用
   - 数据库（SQLDelight）集成

2. **工具改进**：
   - IDE 插件（IntelliJ IDEA）
   - 调试支持（LLDB 集成）
   - 性能分析工具

3. **生态建设**：
   - 常用库的 HarmonyOS 适配
   - 社区交流（Discord/Slack）
   - 教程和视频内容

4. **上游贡献**：
   - 向 JetBrains 提交 PR
   - 参与 KMP 社区讨论
   - 推动官方支持

## 9. 总结

本 MVP 实现指南提供了一个清晰的路径，从 Fork 现有项目到发布可用的工具链。

核心优势：
- 基于现有开源工作（zxystd）
- 快速迭代和验证
- 完整的文档和示例
- 可扩展到生产环境

立即开始实施，4周内即可交付完整 MVP！
