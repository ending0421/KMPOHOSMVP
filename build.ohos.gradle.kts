plugins {
    // 插件应用于子项目
    alias(libs.plugins.kotlinMultiplatform) apply false
    alias(libs.plugins.composeMultiplatform) apply false
    alias(libs.plugins.composeCompiler) apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 全局配置
tasks.register("cleanOhosArtifacts") {
    description = "Clean HarmonyOS build artifacts"
    group = "harmonyos"

    doLast {
        delete(file("ohosApp/entry/libs"))
        println("Cleaned HarmonyOS artifacts")
    }
}
