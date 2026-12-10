#ifndef VK_INSTANCE_INTERNAL_H
#define VK_INSTANCE_INTERNAL_H

#include "backend/metal/vk_metal_backend.h"

#include "vulkan/vulkan_core.h"

struct VkPhysicalDevice_T;

struct VkInstance_T {
    uint32_t apiVersion;
    char* applicationName;
    char* engineName;
    VkMetalDevice metalDevice;
    struct VkPhysicalDevice_T* physicalDevice;
};

void vk_physical_device_destroy(struct VkPhysicalDevice_T* physicalDevice);

#endif