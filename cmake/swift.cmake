separate_arguments(extra UNIX_COMMAND "${SWIFT_ARGS}")

set(build_args
    build
    --package-path "${PACKAGE_PATH}"
    --scratch-path "${SCRATCH_PATH}"
    -c "${CONFIG}"
    --product iosvk-info
    --swift-sdk arm64-apple-ios
    --build-system native
    -Xlinker -dead_strip_dylibs
    -Xswiftc -target -Xswiftc arm64-apple-ios12.0
    -Xlinker -ios_version_min -Xlinker 12.0
    -Xlinker -no_fixup_chains
    ${extra}
)

execute_process(COMMAND "${SWIFT}" ${build_args} RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "swift build failed (exit ${rc})")
endif()

execute_process(COMMAND "${SWIFT}" ${build_args} --show-bin-path
    OUTPUT_VARIABLE bin_path OUTPUT_STRIP_TRAILING_WHITESPACE RESULT_VARIABLE rc)
if(NOT rc EQUAL 0 OR NOT EXISTS "${bin_path}/iosvk-info")
    message(FATAL_ERROR "Could not find the built executable (looked in '${bin_path}')")
endif()

file(REMOVE_RECURSE "${APP_DIR}")
file(MAKE_DIRECTORY "${APP_DIR}")
file(COPY "${bin_path}/iosvk-info" DESTINATION "${APP_DIR}")
file(COPY "${PLIST}" DESTINATION "${APP_DIR}")
file(GLOB icons "${RESOURCES}/*.png")
file(COPY ${icons} DESTINATION "${APP_DIR}")