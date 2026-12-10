add_library(libiosvk STATIC
    src/core/vk_instance.m
    src/core/vk_physical_device.m
    src/core/vk_device.m
    src/core/vk_queue.m
    src/backend/metal/vk_metal_backend.m
    src/loader/vk_dispatch.m
    src/loader/vk_loader.m
)

target_include_directories(libiosvk PUBLIC ${PROJECT_SOURCE_DIR}/include PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_compile_options(libiosvk PRIVATE -Wall -Wextra -fobjc-arc)
target_link_libraries(libiosvk PUBLIC "-framework Foundation" "-framework Metal")
set_target_properties(libiosvk PROPERTIES OUTPUT_NAME iosvk)

install(TARGETS libiosvk ARCHIVE DESTINATION usr/lib COMPONENT iosvk)
install(DIRECTORY "${PROJECT_SOURCE_DIR}/include/vulkan/" DESTINATION usr/include/vulkan COMPONENT iosvk)