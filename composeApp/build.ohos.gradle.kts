import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.plugin.mpp.KotlinNativeTarget

plugins {
    alias(libs.plugins.kotlinMultiplatform)
}

kotlin {
    // HarmonyOS ARM64 target
    linuxArm64("ohosArm64") {
        binaries {
            sharedLib {
                baseName = "composeApp"
                // 不添加额外的链接选项，使用默认配置
                // HarmonyOS 运行时应该能找到必要的系统库
            }
        }
    }

    sourceSets {
        val commonMain by getting {
            dependencies {
                // 只包含基础 Kotlin 依赖，不依赖 Compose
            }
        }

        val ohosArm64Main by getting {
            dependencies {
                // HarmonyOS 特定依赖可以在这里添加
            }
        }

        val commonTest by getting {
            dependencies {
                implementation(libs.kotlin.test)
            }
        }
    }
}

// 配置所有 Kotlin Native 目标
tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinNativeCompile>().configureEach {
    compilerOptions {
        // 优化编译选项
        freeCompilerArgs.addAll(
            "-Xopt-in=kotlin.RequiresOptIn",
            "-Xopt-in=kotlinx.cinterop.ExperimentalForeignApi"
        )
    }
}

// 添加构建后复制任务
val copyOhosArtifacts by tasks.registering(Copy::class) {
    description = "Copy HarmonyOS artifacts to ohosApp directory"
    group = "harmonyos"

    dependsOn("linkDebugSharedOhosArm64")

    from(layout.buildDirectory.file("bin/ohosArm64/debugShared"))
    into(layout.projectDirectory.dir("../ohosApp/entry/libs/arm64-v8a"))

    include("*.so", "*.h")

    doLast {
        println("HarmonyOS artifacts copied successfully!")
        println("Output: ${layout.buildDirectory.file("bin/ohosArm64/debugShared").get()}")
    }
}
