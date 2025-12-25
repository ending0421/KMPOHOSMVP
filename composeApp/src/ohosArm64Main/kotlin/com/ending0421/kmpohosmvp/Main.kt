package com.ending0421.kmpohosmvp

import kotlinx.cinterop.*
import kotlin.experimental.ExperimentalNativeApi
import kotlin.native.concurrent.freeze

// Global arena for persistent string allocations
private val globalArena = Arena()

/**
 * 初始化函数，用于从 HarmonyOS 调用
 * 使用 @CName 注解确保函数名在 C 层可见
 */
@OptIn(ExperimentalForeignApi::class, ExperimentalNativeApi::class)
@CName("KMP_Initialize")
fun initialize(): Boolean {
    return try {
        // 执行初始化逻辑
        println("KMPOHOSMVP initialized successfully")
        true
    } catch (e: Exception) {
        println("Initialization failed: ${e.message}")
        false
    }
}

/**
 * 获取问候消息
 */
@OptIn(ExperimentalForeignApi::class, ExperimentalNativeApi::class)
@CName("KMP_GetGreeting")
fun getGreeting(): CPointer<ByteVar>? {
    return try {
        val greeting = Greeting()
        val message = greeting.greet()
        // Use global arena to keep the string alive
        message.cstr.getPointer(globalArena)
    } catch (e: Exception) {
        println("Failed to get greeting: ${e.message}")
        e.printStackTrace()
        null
    }
}

/**
 * 获取平台名称
 */
@OptIn(ExperimentalForeignApi::class, ExperimentalNativeApi::class)
@CName("KMP_GetPlatformName")
fun getPlatformName(): CPointer<ByteVar>? {
    return try {
        val platform = getPlatform()
        // Use global arena to keep the string alive
        platform.name.cstr.getPointer(globalArena)
    } catch (e: Exception) {
        println("Failed to get platform name: ${e.message}")
        e.printStackTrace()
        null
    }
}
