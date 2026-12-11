#include "vk_instance_internal.h"
#include "backend/metal/vk_metal_backend.h"

#include "vulkan/vulkan_core.h"

#include <stdlib.h>
#include <string.h>

struct VkPhysicalDevice_T {
    VkInstance instance;
    VkMetalDevice metalDevice;
    VkPhysicalDeviceProperties properties;
};

static VkResult vk_physical_device_initialize(VkInstance instance) {
    if (!instance) return VK_ERROR_INITIALIZATION_FAILED;
    if (instance->physicalDevice) return VK_SUCCESS;

    VkMetalDevice metalDevice = NULL;
    if (!vk_metal_device_create(&metalDevice)) return VK_ERROR_INITIALIZATION_FAILED;

    struct VkPhysicalDevice_T* physicalDevice = calloc(1, sizeof(struct VkPhysicalDevice_T));
    if (!physicalDevice) {
        vk_metal_device_destroy(metalDevice);
        return VK_ERROR_OUT_OF_HOST_MEMORY;
    }

    physicalDevice->instance = instance;
    physicalDevice->metalDevice = metalDevice;

    VkPhysicalDeviceProperties* properties = &physicalDevice->properties;
    properties->apiVersion = VK_API_VERSION_1_0;
    properties->driverVersion = VK_MAKE_VERSION(IOSVK_VERSION_MAJOR, IOSVK_VERSION_MINOR, IOSVK_VERSION_PATCH);
    vk_metal_device_get_ids(metalDevice, &properties->vendorID, &properties->deviceID);
    properties->deviceType = VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU;
    vk_metal_device_get_name(metalDevice, properties->deviceName, sizeof(properties->deviceName));

    instance->physicalDevice = physicalDevice;

    return VK_SUCCESS;
}

void vk_physical_device_destroy(struct VkPhysicalDevice_T *physicalDevice) {
    if (!physicalDevice) return;

    vk_metal_device_destroy(physicalDevice->metalDevice);
    free(physicalDevice);
}

VkResult VKAPI_CALL vkEnumeratePhysicalDevices(VkInstance instance, uint32_t *pPhysicalDeviceCount, VkPhysicalDevice *pPhysicalDevices) {
    if (!instance || !pPhysicalDeviceCount) return VK_ERROR_INITIALIZATION_FAILED;

    VkResult result = vk_physical_device_initialize(instance);
    if (result != VK_SUCCESS) return result;

    if (!pPhysicalDevices) {
        *pPhysicalDeviceCount = 1;
        return VK_SUCCESS;
    }
    
    uint32_t capacity = *pPhysicalDeviceCount;
    if (capacity == 0) {
        *pPhysicalDeviceCount = 0;
        return VK_INCOMPLETE;
    }

    pPhysicalDevices[0] = instance->physicalDevice;
    *pPhysicalDeviceCount = 1;

    return VK_SUCCESS;
}

void VKAPI_CALL vkGetPhysicalDeviceProperties(VkPhysicalDevice physicalDevice, VkPhysicalDeviceProperties *pProperties) {
    if (!physicalDevice || !pProperties) return;

    *pProperties = physicalDevice->properties;
}