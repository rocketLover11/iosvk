set(CMAKE_SYSTEM_NAME iOS)
set(CMAKE_SYSTEM_PROCESSOR arm64)

set(IOS_SDK_VERSION "12.4")

if(DEFINED ENV{THEOS})
    set(THEOS_DIR "$ENV{THEOS}")
else()
    set(THEOS_DIR "$ENV{HOME}/theos")
endif()

set(IOS_SDK "${THEOS_DIR}/sdks/iPhoneOS${IOS_SDK_VERSION}.sdk")
if(NOT EXISTS "${IOS_SDK}")
    message(FATAL_ERROR "iOS SDK not found: ${IOS_SDK}")
endif()

set(CMAKE_OSX_SYSROOT "${IOS_SDK}")
set(CMAKE_OSX_ARCHITECTURES arm64)
set(CMAKE_OSX_DEPLOYMENT_TARGET "12.0")

set(CMAKE_C_COMPILER "/usr/bin/clang")
set(CMAKE_OBJC_COMPILER "/usr/bin/clang")
set(CMAKE_LINKER "/usr/bin/ld.lld")

set(CMAKE_EXE_LINKER_FLAGS_INIT "-fuse-ld=lld")
set(CMAKE_MODULE_LINKER_FLAGS_INIT "-fuse-ld=lld")
set(CMAKE_SHARED_LINKER_FLAGS_INIT "-fuse-ld=lld")

set(CMAKE_C_COMPILER_TARGET "arm64-apple-ios12.0")
set(CMAKE_OBJC_COMPILER_TARGET "arm64-apple-ios12.0")

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)