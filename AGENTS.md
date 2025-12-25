# Repository Guidelines

## Project Structure & Module Organization
KMPOHOSMVP splits shared business logic into `composeApp/`, where `src/commonMain` holds multiplatform code and `androidMain`, `iosMain`, and `ohosArm64Main` supply platform glue. C interop specs live under `src/nativeInterop`. HarmonyOS UI assets consume the generated `.so` and headers in `ohosApp/entry`, and documentation lives in `docs/`. Keep the paired Gradle settings (`settings.gradle.kts` vs `settings.ohos.gradle.kts`) and helper scripts aligned whenever directories move or new targets are added.

## Build, Test, and Development Commands
- `./build_android_ios.sh android|ios|both [clean|release]`: orchestrates Gradle to create debug/release APKs and iOS simulator frameworks.
- `./build_ohos.sh`: cleans, links `:composeApp:linkDebugSharedOhosArm64`, and copies outputs into `ohosApp/entry/libs`.
- `./gradlew :composeApp:commonTest`: runs fast Kotlin unit tests; gate every PR on this before full builds.
- `./gradlew :composeApp:assembleDebug` or `:linkDebugSharedOhosArm64`: useful while debugging IDE Gradle sync issues without the wrapper scripts.

## Coding Style & Naming Conventions
Adopt the official Kotlin style: four-space indents, trailing newline, and explicit visibility for public APIs. Package names stay under `com.ending0421.kmpohosmvp`; classes/interfaces use PascalCase, and functions/properties use camelCase. Exported C functions keep the `KMP_` prefix so ArkTS bindings stay stable. ArkTS pages in `ohosApp/entry/src/main/ets` mirror the Kotlin type names. Shell scripts should remain POSIX-compliant and idempotent because CI reuses them verbatim.

## Testing Guidelines
Tests belong in `composeApp/src/commonTest/kotlin` and follow the `*Test` suffix, using `kotlin.test` APIs just like `ComposeAppCommonTest`. Add target-specific smoke tests only when they can run headlessly. Run `./gradlew :composeApp:commonTest` plus the affected platform build (`assembleDebug`, `linkDebugSharedOhosArm64`, or the helper scripts) before pushing. Changes touching exported headers should include an ArkTS integration check inside DevEco Studio or notes on how it was validated.

## Commit & Pull Request Guidelines
History shows Conventional Commits (`feat(project): add initial HarmonyOS and Kotlin Multiplatform support`), so keep using `<type>(<scope>): <summary>` with English descriptions and optional issue IDs. For each PR, provide: a short problem statement, screenshots or log snippets for UI-facing work, confirmation that both helper scripts succeed when shared code changes, and updates to `docs/` when architecture decisions shift. Avoid committing secrets from `local.properties` or HarmonyOS signing files.

## HarmonyOS Configuration Tips
Run `./build_ohos.sh` whenever the shared Kotlin ABI changes so `ohosApp/entry/libs` stays current. After each run, refresh the DevEco Studio project and verify that `libcomposeApp.so` exports the expected `KMP_*` symbols (`nm -D composeApp/.../libcomposeApp.so | grep KMP`). Keep signing assets untracked and drive environment-specific paths through Gradle properties instead of hardcoding them.
