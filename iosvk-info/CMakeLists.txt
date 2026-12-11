add_executable(iosvk-info
    src/main.m
    src/AppDelegate.m
    src/ViewController.m
)

target_include_directories(iosvk-info PRIVATE ${PROJECT_SOURCE_DIR}/external/Vulkan-Headers/include)
target_compile_options(iosvk-info PRIVATE -Wall -Wextra -fobjc-arc)
target_link_libraries(iosvk-info PRIVATE "-framework UIKit" "-framework Foundation")
set(IOSVK_INFO_PLIST "${CMAKE_CURRENT_BINARY_DIR}/Info.plist")
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in" "${IOSVK_INFO_PLIST}" @ONLY)

file(GLOB IOSVK_ICON_FILES CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/Resources/*.png")
set_property(TARGET iosvk-info APPEND PROPERTY LINK_DEPENDS "${IOSVK_INFO_PLIST}" ${IOSVK_ICON_FILES})

set(IOSVK_APP_DIR "${CMAKE_CURRENT_BINARY_DIR}/iosvk-info.app")

add_custom_command(TARGET iosvk-info POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E make_directory "${IOSVK_APP_DIR}"
    COMMAND ${CMAKE_COMMAND} -E copy "$<TARGET_FILE:iosvk-info>" "${IOSVK_APP_DIR}/iosvk-info"
    COMMAND ${CMAKE_COMMAND} -E copy "${IOSVK_INFO_PLIST}" "${IOSVK_APP_DIR}/Info.plist"
    COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_CURRENT_SOURCE_DIR}/Resources" "${IOSVK_APP_DIR}"
    VERBATIM
)

install(DIRECTORY "${IOSVK_APP_DIR}" DESTINATION Applications COMPONENT iosvk_info)