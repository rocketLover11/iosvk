cmake_minimum_required(VERSION 3.25)
set(IOSVK_LIB_VERSION "0.0.5")
set(IOSVK_INFO_VERSION "1.1.0")

project(iosvk VERSION ${IOSVK_LIB_VERSION} LANGUAGES C OBJC)

set(CMAKE_OBJC_STANDARD 11)
set(CMAKE_OBJC_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(IOSVK_PHONE_SSH_TARGET "iphone" CACHE STRING "SSH host alias for the iPhone")

option(IOSVK_BUILD_LIBRARY "Build iOS-VK" ON)
option(IOSVK_BUILD_INFO_APP "Build iOS-VK Info app" ON)

if(IOSVK_BUILD_LIBRARY)
    add_subdirectory(libiosvk)
endif()

if(IOSVK_BUILD_INFO_APP)
    if(NOT IOSVK_BUILD_LIBRARY)
        message(FATAL_ERROR "IOSVK_BUILD_INFO_APP requires IOSVK_BUILD_LIBRARY")
    endif()
    add_subdirectory(iosvk-info)
endif()

set(CMAKE_INSTALL_PREFIX "/" CACHE PATH "Install prefix" FORCE)
set(CPACK_PACKAGING_INSTALL_PREFIX "/")

set(IOSVK_ARCH "iphoneos-arm")

set(CPACK_GENERATOR "DEB")
set(CPACK_PACKAGE_NAME "iosvk")
set(CPACK_PACKAGE_VERSION "${IOSVK_LIB_VERSION}")
set(CPACK_PACKAGE_CONTACT "Gideon Fisher")
set(CPACK_DEB_COMPONENT_INSTALL ON)
set(CPACK_COMPONENTS_ALL iosvk iosvk_info)
set(CPACK_DEBIAN_PACKAGE_MAINTAINER "Gideon Fisher")

set(CPACK_DEBIAN_IOSVK_PACKAGE_NAME "libiosvk")
set(CPACK_DEBIAN_IOSVK_PACKAGE_ARCHITECTURE "${IOSVK_ARCH}")
set(CPACK_DEBIAN_IOSVK_PACKAGE_SECTION "Development")
set(CPACK_DEBIAN_IOSVK_PACKAGE_DEPENDS "ldid")
set(CPACK_DEBIAN_IOSVK_PACKAGE_CONTROL_EXTRA "${CMAKE_SOURCE_DIR}/packaging/libiosvk/DEBIAN/postinst")
set(CPACK_DEBIAN_IOSVK_DESCRIPTION "A library for using Vulkan on iOS using Metal")
set(CPACK_DEBIAN_IOSVK_FILE_NAME "libiosvk_${IOSVK_LIB_VERSION}_${IOSVK_ARCH}.deb")

set(CPACK_DEBIAN_IOSVK_INFO_PACKAGE_NAME "iosvk-info")
set(CPACK_DEBIAN_IOSVK_INFO_PACKAGE_ARCHITECTURE "${IOSVK_ARCH}")
set(CPACK_DEBIAN_IOSVK_INFO_PACKAGE_SECTION "Utilities")
set(CPACK_DEBIAN_IOSVK_INFO_PACKAGE_DEPENDS "ldid, libiosvk")
set(CPACK_DEBIAN_IOSVK_INFO_DESCRIPTION "An app for checking iOS-VK info")
set(CPACK_DEBIAN_IOSVK_INFO_FILE_NAME "iosvk-info_${IOSVK_INFO_VERSION}_${IOSVK_ARCH}.deb")
set(CPACK_DEBIAN_IOSVK_INFO_PACKAGE_CONTROL_EXTRA "${CMAKE_SOURCE_DIR}/packaging/iosvk-info/DEBIAN/postinst")

include(CPack)

find_program(IOSVK_SSH_EXECUTABLE ssh REQUIRED)
find_program(IOSVK_SCP_EXECUTABLE scp REQUIRED)

add_custom_target(iosvk-build)

if(IOSVK_BUILD_LIBRARY)
    add_dependencies(iosvk-build libiosvk)
endif()

if(IOSVK_BUILD_INFO_APP)
    add_dependencies(iosvk-build iosvk-info)
endif()

add_custom_target(iosvk-package
    COMMAND "${CMAKE_COMMAND}"
        "-DBUILD_DIR=${CMAKE_BINARY_DIR}"
        "-DCPACK_COMMAND=${CMAKE_CPACK_COMMAND}"
        "-DLIB_VERSION=${IOSVK_LIB_VERSION}"
        "-DINFO_VERSION=${IOSVK_INFO_VERSION}"
        "-DLIB_DEB=libiosvk_${IOSVK_LIB_VERSION}_${IOSVK_ARCH}.deb"
        "-DINFO_DEB=iosvk-info_${IOSVK_INFO_VERSION}_${IOSVK_ARCH}.deb"
        -P "${CMAKE_SOURCE_DIR}/cmake/package.cmake"
    WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
    USES_TERMINAL
)

add_dependencies(iosvk-package iosvk-build)

set(IOSVK_LIBRARY_PACKAGE "${CMAKE_BINARY_DIR}/libiosvk_${IOSVK_LIB_VERSION}_${IOSVK_ARCH}.deb")
set(IOSVK_INFO_PACKAGE "${CMAKE_BINARY_DIR}/iosvk-info_${IOSVK_INFO_VERSION}_${IOSVK_ARCH}.deb")

add_custom_target(iosvk-install-phone
    COMMAND "${IOSVK_SCP_EXECUTABLE}" "${IOSVK_LIBRARY_PACKAGE}" "${IOSVK_PHONE_SSH_TARGET}:/tmp/libiosvk.deb"
    COMMAND "${IOSVK_SCP_EXECUTABLE}" "${IOSVK_INFO_PACKAGE}" "${IOSVK_PHONE_SSH_TARGET}:/tmp/iosvk-info.deb"
    COMMAND "${IOSVK_SSH_EXECUTABLE}" "${IOSVK_PHONE_SSH_TARGET}" "dpkg -i /tmp/libiosvk.deb /tmp/iosvk-info.deb"
    COMMAND "${IOSVK_SSH_EXECUTABLE}" "${IOSVK_PHONE_SSH_TARGET}" "rm -f /tmp/libiosvk.deb /tmp/iosvk-info.deb"
    DEPENDS iosvk-package
    USES_TERMINAL
)