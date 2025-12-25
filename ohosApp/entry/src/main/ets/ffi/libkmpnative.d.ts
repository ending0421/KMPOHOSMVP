/**
 * Type declarations for libkmpnative.so NAPI module
 *
 * This file provides TypeScript type definitions for the native
 * NAPI wrapper that interfaces with Kotlin Native library.
 */

declare module 'libkmpnative.so' {
  /**
   * NAPI module interface for Kotlin Native library
   */
  interface KmpNativeModule {
    /**
     * Initialize the KMP module
     * @returns true if initialization succeeded, false otherwise
     */
    initialize(): boolean;

    /**
     * Get greeting message from Kotlin
     * @returns Greeting string
     */
    getGreeting(): string;

    /**
     * Get platform name from Kotlin
     * @returns Platform name string
     */
    getPlatformName(): string;
  }

  const kmpNativeModule: KmpNativeModule;
  export default kmpNativeModule;
}
