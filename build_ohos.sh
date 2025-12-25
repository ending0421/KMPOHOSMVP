#!/bin/bash

# HarmonyOS 构建脚本
# 用于编译 Kotlin Multiplatform 代码为 HarmonyOS 可用的 .so 库

set -e

echo "======================================"
echo "Starting HarmonyOS Build Process"
echo "======================================"

# 1. 清理之前的构建产物
echo ""
echo "Step 1: Cleaning previous build artifacts..."
./gradlew clean -c settings.ohos.gradle.kts

# 2. 编译 HarmonyOS ARM64 Shared Library
echo ""
echo "Step 2: Building HarmonyOS ARM64 Shared Library..."
./gradlew -c settings.ohos.gradle.kts :composeApp:linkDebugSharedOhosArm64

# 3. 检查构建产物
echo ""
echo "Step 3: Verifying build artifacts..."
BUILD_DIR="composeApp/build/bin/ohosArm64/debugShared"

if [ -f "$BUILD_DIR/libcomposeApp.so" ]; then
    echo "✓ Found libcomposeApp.so"
    ls -lh "$BUILD_DIR/libcomposeApp.so"
else
    echo "✗ libcomposeApp.so not found!"
    exit 1
fi

if [ -f "$BUILD_DIR/libcomposeApp_api.h" ]; then
    echo "✓ Found libcomposeApp_api.h"
    ls -lh "$BUILD_DIR/libcomposeApp_api.h"
else
    echo "⚠ Warning: libcomposeApp_api.h not found"
fi

# 4. 创建 ohosApp 目录（如果不存在）
echo ""
echo "Step 4: Preparing ohosApp directory..."
mkdir -p ohosApp/entry/libs/arm64-v8a

# 5. 复制构建产物到 ohosApp
echo ""
echo "Step 5: Copying artifacts to ohosApp..."
cp "$BUILD_DIR/libcomposeApp.so" ohosApp/entry/libs/arm64-v8a/
if [ -f "$BUILD_DIR/libcomposeApp_api.h" ]; then
    cp "$BUILD_DIR/libcomposeApp_api.h" ohosApp/entry/libs/
fi

echo ""
echo "======================================"
echo "Build Completed Successfully!"
echo "======================================"
echo ""
echo "Artifacts location:"
echo "  - Library: ohosApp/entry/libs/arm64-v8a/libcomposeApp.so"
echo "  - Header:  ohosApp/entry/libs/libcomposeApp_api.h"
echo ""
echo "Next steps:"
echo "  1. Open ohosApp with DevEco Studio"
echo "  2. Configure the native library loading"
echo "  3. Build and run the HarmonyOS application"
echo ""
