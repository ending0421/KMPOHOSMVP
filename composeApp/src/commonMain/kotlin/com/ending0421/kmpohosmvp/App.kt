package com.ending0421.kmpohosmvp

/**
 * 应用的业务逻辑类
 * 不依赖于任何 UI 框架，可以在所有平台上使用（包括 HarmonyOS）
 *
 * 注意：UI 层（App Composable 函数）在平台特定的源集中实现
 */
class AppViewModel {
    private val greeting = Greeting()

    fun getGreeting(): String {
        return greeting.greet()
    }

    fun getPlatformInfo(): String {
        val platform = getPlatform()
        return "Running on: ${platform.name}"
    }

    fun getAppName(): String {
        return "KMP HarmonyOS MVP"
    }

    fun getVersion(): String {
        return "1.0.0"
    }
}
