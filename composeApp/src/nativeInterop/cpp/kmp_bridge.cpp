#include "kmp_bridge.h"
#include <cstring>
#include <cstdio>

/**
 * C++ 实现业务逻辑
 * 这些函数将被 HarmonyOS NAPI 调用
 */

int kmp_bridge_initialize() {
    printf("[KMP Bridge C++] kmp_bridge_initialize() called\n");
    // 执行初始化逻辑
    return 1;  // 成功
}

const char* kmp_bridge_get_greeting() {
    printf("[KMP Bridge C++] kmp_bridge_get_greeting() called\n");

    // 创建问候消息
    const char* message = "Hello from Kotlin Multiplatform on HarmonyOS!";

    // 分配新内存并复制字符串
    char* result = new char[strlen(message) + 1];
    strcpy(result, message);

    printf("[KMP Bridge C++] Returning: %s\n", result);
    return result;
}

const char* kmp_bridge_get_platform_name() {
    printf("[KMP Bridge C++] kmp_bridge_get_platform_name() called\n");

    // 返回平台信息
    const char* platform = "HarmonyOS (via C++ Bridge)";

    // 分配新内存并复制字符串
    char* result = new char[strlen(platform) + 1];
    strcpy(result, platform);

    printf("[KMP Bridge C++] Returning: %s\n", result);
    return result;
}
