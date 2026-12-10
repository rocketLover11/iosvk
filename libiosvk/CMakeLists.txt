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
set_target_properties(libiosvk PROPERTIES OUTPUT_NAME iosvk PUBLIC_HEADER "${PROJECT_SOURCE_DIR}/include/vulkan/vulkan.h")

install(TARGETS libiosvk ARCHIVE DESTINATION lib PUBLIC_HEADER DESTINATION include/vulkan COMPONENT iosvk)
install(DIRECTORY "${PROJECT_SOURCE_DIR}/include/vulkan/" DESTINATION include/vulkan COMPONENT iosvk)