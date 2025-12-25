# Kotlin Multiplatform Runtime Notes

## Runtime 架构认知
- **共享核心**：KMP 的 Kotlin/Native runtime 提供内存管理、线程模型、IO/集合库等能力，所有非 JVM target（iOS、HarmonyOS、Wasm、Linux 等）都会加载相同的 runtime 数据段与元数据表格。
- **目标产物**：对于 iOS 会生成 `.framework` 或 `.a`，HarmonyOS/其他 Linux ARM64 target 则生成 `.so`。runtime 会和业务代码一起被链接，包含元数据（type info、函数指针表）、对象分配器以及 freeze/atomic 设施。
- **编译阶段**：Kotlin/Native 先把 Kotlin IR Lowering 成平台中立 IR，再由 LLVM 后端生成目标架构机器码；runtime 本身也是一组 LLVM bitcode，最后由 LTO 合并。
- **内存模型**：2.0+ 默认启用了 `new memory manager`，支持按线程分离的 GC 与原子引用。它避免旧版的全局冻结限制，允许在 Swift/ArkTS 回调上更自然地传递 Kotlin 对象。

## Runtime 在 iOS/HarmonyOS 的具体表现
### iOS
1. **绑定方式**：导出 Objective-C 头（`-generateObjCHeader`）后可以被 Swift/ObjC 调用；runtime 负责把 Kotlin 对象映射为 `KotlinBase` 子类，并提供 autorelease 集成。
2. **调度模型**：默认使用 Kotlin/Native 的 worker + main dispatcher；在 iOS 上可以桥接 `DispatchQueue.main`。
3. **异常与日志**：Runtime 将 Kotlin 异常包装为 `NSError`，或在 Swift 侧暴露 `KotlinException`。日志可通过 `println` -> `NSLog`。

### HarmonyOS (Linux ARM64)
1. **加载方式**：ArkTS 通过 FFI `loadNativeLibrary` 加载 `.so`，K/N runtime 初始化函数需暴露为 `extern "C"` (`@CName`).
2. **线程/事件循环**：HarmonyOS Stage 模型依赖 ArkTS 事件循环，Kotlin runtime 则提供自己的事件队列，需要通过 `Dispatchers.Main` + ArkTS UI thread 进行绑定（一般在 ArkTS 侧提供回调队列）。
3. **异常处理**：Kotlin runtime 抛出的异常需要通过返回码或 C API error struct 上浮，否则 ArkTS 只会看到进程崩溃。

## 可行的优化方向
### 1. 产物体积
- 启用 `linkerOpts("-dead_strip")`、`binaryOptions["linkerOptimization"] = "true"`，裁剪无用 runtime 符号。
- 使用 `kotlin.native.cacheKind=static`，在 iOS/HarmonyOS Release 产物中关闭调试符号或通过 `strip` 处理 `.so`。

### 2. 启动与初始化
- 避免在 `Kotlin_initRuntimeIfNeeded` 中做重 CPU 工作，把资源加载放到 ArkTS/Swift 层懒加载。
- 在 iOS 使用 App Startup hooks（`@UIApplicationMain` 里延后初始化）；在 HarmonyOS `AbilityStage.onCreate` 里延迟加载 `.so`。

### 3. 线程与协程模型
- 使用 `Dispatchers.Main` + `MainDispatcherFactory` 自定义实现，让协程直接映射到 CFRunLoop（iOS）或 ArkTS UI 线程（Harmony）。
- 通过 `kotlin.native.binary.memoryModel=strict` 保证可预测的内存语义，避免 ArkTS/Swift 中的共享可变状态导致 freeze。

### 4. FFI/ABI 接口
- 定义窄化的 C 接口：把 Compose/业务状态序列化成 FlatBuffer/JSON，再由 ArkTS/Swift 渲染，减少跨语言调用频率。
- 使用 `memScoped` + `StableRef` 管理回调指针，iOS/Harmony 都可注册回调并确保在 runtime 销毁前释放。

### 5. 调试与可观测性
- 在 iOS 通过 `Tools -> Memory Graph` + `kotlin.native.binary.freezing.enabled=false` 追踪泄漏，与 Xcode Instruments 结合。
- 在 HarmonyOS 通过 `hilog` 打印 runtime hook，或在 `.so` 中添加自定义 `konan_ltrace` 钩子。

### 6. 构建流程
- 将 iOS/Harmony 的 Gradle 构建拆分（`settings.ohos.gradle.kts`），分别锁定 Kotlin/Gradle 版本，复用缓存，避免因 Compose 依赖导致的 resolution 失败。
- 配置 `XCFramework` + `.so` 自动复制脚本，保持导出的符号文件（`nm -gU`）稳定，方便做 ABI 兼容性检测。

## 实战建议
1. **模块划分**：尽量保证 `commonMain` 不依赖 UI；面向 ArkTS/Swift 实现窄接口。
2. **FFI 包装层**：在 iOS 写 Swift Facade；在 Harmony 写 ArkTS `NativeBridge`，封装初始化、线程、错误转换。
3. **持续验证**：每次修改 Kotlin ABI 都要运行 `nm`/`otool -Iv` 检查符号变化，更新 ArkTS/Swift 调用层，避免运行期崩溃。
4. **文档**：记录编译器版本、Gradle 参数、FFI 初始化流程，方便其他团队重现。
