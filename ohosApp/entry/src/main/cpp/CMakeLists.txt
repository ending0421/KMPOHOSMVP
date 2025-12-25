# CMakeLists.txt for KMP HarmonyOS Bridge
cmake_minimum_required(VERSION 3.5.0)
project(KmpNative)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 定位共享 C++ 源代码
# 当前路径: ohosApp/entry/src/main/cpp/CMakeLists.txt
# 目标路径: composeApp/src/nativeInterop/cpp/kmp_bridge.cpp
get_filename_component(CURRENT_CMAKE_REALPATH "${CMAKE_CURRENT_LIST_FILE}" REALPATH)
get_filename_component(CURRENT_DIR "${CURRENT_CMAKE_REALPATH}" DIRECTORY)

# 从 ohosApp/entry/src/main/cpp 回到项目根目录 (需要 5 个 ..)
get_filename_component(REPO_ROOT "${CURRENT_DIR}/../../../../.." REALPATH)

set(SHARED_CPP_DIR "${REPO_ROOT}/composeApp/src/nativeInterop/cpp")
set(SHARED_CPP_SOURCE "${SHARED_CPP_DIR}/kmp_bridge.cpp")

# 调试信息
message(STATUS "Current CMake file: ${CMAKE_CURRENT_LIST_FILE}")
message(STATUS "Current directory: ${CURRENT_DIR}")
message(STATUS "Repository root: ${REPO_ROOT}")
message(STATUS "Shared C++ directory: ${SHARED_CPP_DIR}")
message(STATUS "Shared C++ source: ${SHARED_CPP_SOURCE}")

if(NOT EXISTS "${SHARED_CPP_SOURCE}")
    message(FATAL_ERROR "Shared C++ implementation not found at ${SHARED_CPP_SOURCE}")
endif()

message(STATUS "Found shared C++ source: ${SHARED_CPP_SOURCE}")

# 包含共享 C++ 头文件目录
include_directories(${SHARED_CPP_DIR})

# 创建共享库：NAPI 包装器 + 共享 C++ 实现
add_library(kmpnative SHARED
    napi_init.cpp           # NAPI 绑定代码
    ${SHARED_CPP_SOURCE}    # 共享 C++ 实现
)

# 链接 NAPI 和日志库
target_link_libraries(kmpnative PUBLIC
    libace_napi.z.so
    libhilog_ndk.z.so
)
