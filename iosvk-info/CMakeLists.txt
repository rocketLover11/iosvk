add_executable(iosvk-info
    src/main.m
    src/AppDelegate.m
    src/ViewController.m
)

target_include_directories(iosvk-info PRIVATE ${PROJECT_SOURCE_DIR}/include)
target_compile_options(iosvk-info PRIVATE -Wall -Wextra -fobjc-arc)
target_link_libraries(iosvk-info PRIVATE libiosvk "-framework UIKit" "-framework Foundation" "-framework Metal")
set_target_properties(iosvk-info PROPERTIES
    MACOSX_BUNDLE_GUI_IDENTIFIER "net.rktlvr.iosvk.info"
    MACOSX_BUNDLE_BUNDLE_NAME "iOS-VK Info"
    MACOSX_BUNDLE_SHORT_VERSION_STRING "1.0.0"
    MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist"
)

file(GLOB IOSVK_ICON_FILES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/Resources/*.png")
set_property(TARGET iosvk-info APPEND PROPERTY LINK_DEPENDS
    "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist" ${IOSVK_ICON_FILES})

set(IOSVK_APP_DIR "${CMAKE_CURRENT_BINARY_DIR}/iosvk-info.app")

add_custom_command(TARGET iosvk-info POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "${IOSVK_APP_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy "$<TARGET_FILE:iosvk-info>" "${IOSVK_APP_DIR}/iosvk-info"
    COMMAND ${CMAKE_COMMAND} -E copy "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist" "${IOSVK_APP_DIR}/Info.plist"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_CURRENT_SOURCE_DIR}/Resources" "${IOSVK_APP_DIR}"
    VERBATIM
)

install(DIRECTORY "${IOSVK_APP_DIR}" DESTINATION Applications COMPONENT iosvk_info)