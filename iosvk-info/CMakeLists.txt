set(IOSVK_SWIFT_BUILD_ARGS "" CACHE STRING "Extra arguments for 'swift build' (for example the Swift SDK for iOS: --swift-sdk <id>)")

set(IOSVK_INFO_PLIST "${CMAKE_CURRENT_BINARY_DIR}/Info.plist")
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in" "${IOSVK_INFO_PLIST}" @ONLY)

set(IOSVK_APP_DIR "${CMAKE_CURRENT_BINARY_DIR}/iosvk-info.app")

find_program(IOSVK_SWIFT_EXECUTABLE swift REQUIRED)

string(TOLOWER "${CMAKE_BUILD_TYPE}" IOSVK_SWIFT_CONFIG)
if(NOT IOSVK_SWIFT_CONFIG STREQUAL "release")
    set(IOSVK_SWIFT_CONFIG "debug")
endif()

add_custom_target(iosvk-info ALL
    COMMAND "${CMAKE_COMMAND}"
        "-DSWIFT=${IOSVK_SWIFT_EXECUTABLE}"
        "-DSWIFT_ARGS=${IOSVK_SWIFT_BUILD_ARGS}"
        "-DCONFIG=${IOSVK_SWIFT_CONFIG}"
        "-DPACKAGE_PATH=${CMAKE_CURRENT_SOURCE_DIR}"
        "-DSCRATCH_PATH=${CMAKE_CURRENT_BINARY_DIR}/swiftpm"
        "-DAPP_DIR=${IOSVK_APP_DIR}"
        "-DPLIST=${IOSVK_INFO_PLIST}"
        "-DRESOURCES=${CMAKE_CURRENT_SOURCE_DIR}/Resources"
        -P "${PROJECT_SOURCE_DIR}/cmake/swift.cmake"
    USES_TERMINAL
    VERBATIM
)

install(DIRECTORY "${IOSVK_APP_DIR}" DESTINATION Applications COMPONENT iosvk_info)