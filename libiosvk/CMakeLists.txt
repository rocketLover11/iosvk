add_library(libiosvk SHARED
    src/core/vk_instance.m
    src/core/vk_physical_device.m
    src/core/vk_device.m
    src/core/vk_queue.m
    src/backend/metal/vk_metal_backend.m
    src/loader/vk_dispatch.m
    src/loader/vk_loader.m
)

target_include_directories(libiosvk PRIVATE ${PROJECT_SOURCE_DIR}/external/Vulkan-Headers/include ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_compile_definitions(libiosvk PRIVATE IOSVK_VERSION_MAJOR=${PROJECT_VERSION_MAJOR} IOSVK_VERSION_MINOR=${PROJECT_VERSION_MINOR} IOSVK_VERSION_PATCH=${PROJECT_VERSION_PATCH})
target_compile_options(libiosvk PRIVATE -Wall -Wextra -fobjc-arc -fvisibility=hidden)
target_link_libraries(libiosvk PUBLIC "-framework Foundation" "-framework Metal")
set_target_properties(libiosvk PROPERTIES OUTPUT_NAME iosvk INSTALL_NAME_DIR "/usr/lib" BUILD_WITH_INSTALL_RPATH ON)

install(TARGETS libiosvk LIBRARY DESTINATION usr/lib COMPONENT iosvk)