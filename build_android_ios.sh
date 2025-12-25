#!/bin/bash

# Android & iOS 构建脚本
# 用于编译 Kotlin Multiplatform 的 Android 和 iOS 目标

set -e

echo "======================================"
echo "Starting Android & iOS Build Process"
echo "======================================"

# 显示帮助信息
show_help() {
    echo ""
    echo "Usage: ./build_android_ios.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  android      - Build Android Debug APK"
    echo "  ios          - Build iOS Framework for Simulator"
    echo "  both         - Build both Android and iOS (default)"
    echo "  clean        - Clean all build artifacts first"
    echo "  release      - Build release variants"
    echo ""
    echo "Examples:"
    echo "  ./build_android_ios.sh android"
    echo "  ./build_android_ios.sh ios"
    echo "  ./build_android_ios.sh both clean"
    echo ""
}

# 解析参数
BUILD_TARGET="both"
DO_CLEAN=false
BUILD_TYPE="Debug"

for arg in "$@"; do
    case $arg in
        android)
            BUILD_TARGET="android"
            ;;
        ios)
            BUILD_TARGET="ios"
            ;;
        both)
            BUILD_TARGET="both"
            ;;
        clean)
            DO_CLEAN=true
            ;;
        release)
            BUILD_TYPE="Release"
            ;;
        help|-h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            show_help
            exit 1
            ;;
    esac
done

# 清理构建产物
if [ "$DO_CLEAN" = true ]; then
    echo ""
    echo "Step 0: Cleaning previous build artifacts..."
    ./gradlew clean
fi

# 构建 Android
build_android() {
    echo ""
    echo "======================================"
    echo "Building Android $BUILD_TYPE"
    echo "======================================"

    if [ "$BUILD_TYPE" = "Release" ]; then
        ./gradlew :composeApp:assembleRelease
        APK_PATH="composeApp/build/outputs/apk/release/composeApp-release.apk"
    else
        ./gradlew :composeApp:assembleDebug
        APK_PATH="composeApp/build/outputs/apk/debug/composeApp-debug.apk"
    fi

    if [ -f "$APK_PATH" ]; then
        echo ""
        echo "✓ Android APK built successfully!"
        echo "  Location: $APK_PATH"
        ls -lh "$APK_PATH"
    else
        echo "✗ Android APK not found!"
        exit 1
    fi
}

# 构建 iOS
build_ios() {
    echo ""
    echo "======================================"
    echo "Building iOS Framework ($BUILD_TYPE)"
    echo "======================================"

    TASK_NAME="link${BUILD_TYPE}FrameworkIosSimulatorArm64"
    ./gradlew :composeApp:$TASK_NAME

    FRAMEWORK_PATH="composeApp/build/bin/iosSimulatorArm64/${BUILD_TYPE}Framework/ComposeApp.framework"

    if [ -d "$FRAMEWORK_PATH" ]; then
        echo ""
        echo "✓ iOS Framework built successfully!"
        echo "  Location: $FRAMEWORK_PATH"
        ls -lh "$FRAMEWORK_PATH"
    else
        echo "✗ iOS Framework not found!"
        exit 1
    fi
}

# 根据选择执行构建
case $BUILD_TARGET in
    android)
        build_android
        ;;
    ios)
        build_ios
        ;;
    both)
        build_android
        build_ios
        ;;
esac

echo ""
echo "======================================"
echo "Build Completed Successfully!"
echo "======================================"
echo ""

if [ "$BUILD_TARGET" = "android" ] || [ "$BUILD_TARGET" = "both" ]; then
    echo "Android Next Steps:"
    echo "  - Install: adb install $APK_PATH"
    echo "  - Or open in Android Studio and run"
    echo ""
fi

if [ "$BUILD_TARGET" = "ios" ] || [ "$BUILD_TARGET" = "both" ]; then
    echo "iOS Next Steps:"
    echo "  - Open iosApp/iosApp.xcodeproj in Xcode"
    echo "  - Build and run on iOS Simulator"
    echo ""
fi
