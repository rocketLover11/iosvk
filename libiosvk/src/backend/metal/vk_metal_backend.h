#ifndef VK_METAL_BACKEND_H
#define VK_METAL_BACKEND_H

#include <stddef.h>

typedef void* VkMetalDevice;

int vk_metal_device_create(VkMetalDevice* handle);
void vk_metal_device_destroy(VkMetalDevice handle);
size_t vk_metal_device_get_name(VkMetalDevice handle, char* buffer, size_t capacity);

#endif