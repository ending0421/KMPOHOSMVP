/**
 * NAPI Wrapper for KMP C++ Bridge
 *
 * This file provides a Node-API wrapper around the shared C++ bridge
 */

#include "napi/native_api.h"
#include "kmp_bridge.h"  // 引用共享的 C++ 头文件
#include <hilog/log.h>

// Log constants
static constexpr unsigned int KMP_LOG_DOMAIN = 0x0001;
static constexpr const char* KMP_LOG_TAG = "KmpNative";

/**
 * NAPI function: initialize
 * Initializes the KMP module
 */
static napi_value Initialize(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] Initialize() called");

    int result = kmp_bridge_initialize();

    napi_value napiResult;
    napi_get_boolean(env, result == 1, &napiResult);

    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] Initialize returned: %{public}d", result);
    return napiResult;
}

/**
 * NAPI function: getGreeting
 * Returns the greeting message
 */
static napi_value GetGreeting(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] GetGreeting() called");

    const char* greeting = kmp_bridge_get_greeting();

    napi_value result;
    napi_create_string_utf8(env, greeting, NAPI_AUTO_LENGTH, &result);

    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] GetGreeting returned: %{public}s", greeting);

    // 释放 C++ 分配的内存
    delete[] greeting;

    return result;
}

/**
 * NAPI function: getPlatformName
 * Returns the platform name
 */
static napi_value GetPlatformName(napi_env env, napi_callback_info info) {
    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] GetPlatformName() called");

    const char* platformName = kmp_bridge_get_platform_name();

    napi_value result;
    napi_create_string_utf8(env, platformName, NAPI_AUTO_LENGTH, &result);

    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] GetPlatformName returned: %{public}s", platformName);

    // 释放 C++ 分配的内存
    delete[] platformName;

    return result;
}

/**
 * Module initialization
 */
EXTERN_C_START
static napi_value Init(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"initialize", nullptr, Initialize, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"getGreeting", nullptr, GetGreeting, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"getPlatformName", nullptr, GetPlatformName, nullptr, nullptr, nullptr, napi_default, nullptr},
    };

    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);

    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] Module initialized");
    return exports;
}
EXTERN_C_END

/**
 * Module definition
 */
static napi_module demoModule = {
    .nm_version = 1,
    .nm_flags = 0,
    .nm_filename = nullptr,
    .nm_register_func = Init,
    .nm_modname = "kmpnative",  // 模块名称
    .nm_priv = ((void*)0),
    .reserved = { 0 },
};

/**
 * Module registration
 */
extern "C" __attribute__((constructor)) void RegisterModule() {
    napi_module_register(&demoModule);
    OH_LOG_Print(LOG_APP, LOG_INFO, KMP_LOG_DOMAIN, KMP_LOG_TAG,
                 "[NAPI] Module registered");
}
