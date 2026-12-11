#ifndef VK_METAL_BACKEND_H
#define VK_METAL_BACKEND_H

#include <stddef.h>
#include <stdint.h>

typedef void* VkMetalDevice;

typedef enum VkMetalDeviceType {
    VK_METAL_DEVICE_TYPE_UNKNOWN = 0,
    VK_METAL_DEVICE_TYPE_INTEGRATED = 1
} VkMetalDeviceType;

int vk_metal_device_create(VkMetalDevice* handle);
void vk_metal_device_destroy(VkMetalDevice handle);
size_t vk_metal_device_get_name(VkMetalDevice handle, char* buffer, size_t capacity);
void vk_metal_device_get_ids(VkMetalDevice handle, uint32_t* vendorId, uint32_t* deviceId);
VkMetalDeviceType vk_metal_device_get_type(VkMetalDevice handle);

#endif