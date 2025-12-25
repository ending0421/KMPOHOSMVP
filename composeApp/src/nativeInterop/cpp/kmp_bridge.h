#ifndef KMP_BRIDGE_H
#define KMP_BRIDGE_H

#ifdef __cplusplus
extern "C" {
#endif

/**
 * 初始化 KMP 模块
 * @return 成功返回 1，失败返回 0
 */
int kmp_bridge_initialize();

/**
 * 获取问候消息
 * @return C 字符串指针，调用者负责释放
 */
const char* kmp_bridge_get_greeting();

/**
 * 获取平台名称
 * @return C 字符串指针，调用者负责释放
 */
const char* kmp_bridge_get_platform_name();

#ifdef __cplusplus
}
#endif

#endif // KMP_BRIDGE_H
