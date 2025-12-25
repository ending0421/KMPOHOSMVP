/**
 * Kotlin Multiplatform Native 库 FFI 接口
 *
 * 本文件定义了如何通过 HarmonyOS 的 Node-API
 * 调用 Kotlin Native 编译生成的 libcomposeApp.so 动态库
 */

import hilog from '@ohos.hilog';
// 导入 NAPI 包装器模块
import kmpNativeModule from 'libkmpnative.so';

const TAG = 'KmpNative';
const DOMAIN = 0x0001;

/**
 * KMP Native 库管理类
 */
export class KmpNativeModule {
  private initialized: boolean = false;

  /**
   * 加载 Kotlin Native 动态库
   * @returns true 表示加载成功
   */
  load(): boolean {
    try {
      hilog.info(DOMAIN, TAG, 'Loading Kotlin Native library...');

      // 检查 native 模块是否成功导入
      if (!kmpNativeModule) {
        hilog.error(DOMAIN, TAG, 'Failed to load library: module is null');
        return false;
      }

      hilog.info(DOMAIN, TAG, 'Kotlin Native library loaded successfully');
      return true;
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(DOMAIN, TAG, `Failed to load library: ${errorMsg}`);
      return false;
    }
  }

  /**
   * 初始化 KMP 模块
   * @returns true 表示初始化成功
   */
  initialize(): boolean {
    try {
      if (!kmpNativeModule || !kmpNativeModule.initialize) {
        hilog.error(DOMAIN, TAG, 'Native module or initialize function not found');
        return false;
      }

      const result: boolean = kmpNativeModule.initialize();
      this.initialized = result;

      if (result) {
        hilog.info(DOMAIN, TAG, 'KMP module initialized successfully');
      } else {
        hilog.error(DOMAIN, TAG, 'KMP module initialization failed');
      }

      return result;
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(DOMAIN, TAG, `Failed to initialize: ${errorMsg}`);
      return false;
    }
  }

  /**
   * 获取问候消息
   * @returns 问候字符串，失败返回空字符串
   */
  getGreeting(): string {
    if (!this.initialized || !kmpNativeModule) {
      hilog.error(DOMAIN, TAG, 'Module not initialized');
      return '';
    }

    try {
      if (!kmpNativeModule.getGreeting) {
        hilog.error(DOMAIN, TAG, 'getGreeting function not found');
        return 'Error: function not found';
      }

      const greeting: string = kmpNativeModule.getGreeting();
      hilog.info(DOMAIN, TAG, `Got greeting: ${greeting}`);
      return greeting;
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(DOMAIN, TAG, `Failed to get greeting: ${errorMsg}`);
      return `Error: ${errorMsg}`;
    }
  }

  /**
   * 获取平台名称
   * @returns 平台名称字符串，失败返回空字符串
   */
  getPlatformName(): string {
    if (!this.initialized || !kmpNativeModule) {
      hilog.error(DOMAIN, TAG, 'Module not initialized');
      return '';
    }

    try {
      if (!kmpNativeModule.getPlatformName) {
        hilog.error(DOMAIN, TAG, 'getPlatformName function not found');
        return 'Error: function not found';
      }

      const platformName: string = kmpNativeModule.getPlatformName();
      hilog.info(DOMAIN, TAG, `Got platform name: ${platformName}`);
      return platformName;
    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(DOMAIN, TAG, `Failed to get platform name: ${errorMsg}`);
      return `Error: ${errorMsg}`;
    }
  }

  /**
   * 卸载库（清理资源）
   */
  unload(): void {
    this.initialized = false;
    hilog.info(DOMAIN, TAG, 'Kotlin Native library unloaded');
  }
}

/**
 * 全局单例实例
 */
export const kmpNative = new KmpNativeModule();
