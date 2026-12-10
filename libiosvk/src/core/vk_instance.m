#include "backend/metal/vk_metal_backend.h"
#import <Foundation/Foundation.h>

#include "vk_instance_internal.h"

#include "vulkan/vulkan.h"

#include <stdlib.h>
#include <string.h>

static char* vk_strdup(const char* string) {
    if (!string) return NULL;

    size_t length = strlen(string) + 1;
    char* result = malloc(length);
    if (result) memcpy(result, string, length);

    return result;
}

VkResult VKAPI_CALL vkCreateInstance(const VkInstanceCreateInfo *pCreateInfo, const VkAllocationCallbacks *pAllocator, VkInstance *pInstance) {
    (void)pAllocator;

    if (!pCreateInfo || !pInstance) return VK_ERROR_INITIALIZATION_FAILED;
    *pInstance = NULL;
    if (pCreateInfo->sType != VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO) return VK_ERROR_INITIALIZATION_FAILED;
    if (pCreateInfo->enabledLayerCount != 0) return VK_ERROR_LAYER_NOT_PRESENT;
    if (pCreateInfo->enabledExtensionCount != 0) return VK_ERROR_EXTENSION_NOT_PRESENT;

    VkInstance instance = calloc(1, sizeof(struct VkInstance_T));
    if (!instance) return VK_ERROR_OUT_OF_HOST_MEMORY;
    instance->apiVersion = VK_API_VERSION_1_0;

    if (pCreateInfo->pApplicationInfo) {
        const VkApplicationInfo* app = pCreateInfo->pApplicationInfo;
        if (app->sType != VK_STRUCTURE_TYPE_APPLICATION_INFO) {
            free(instance);
            return VK_ERROR_INITIALIZATION_FAILED;
        }

        instance->applicationName = vk_strdup(app->pApplicationName);
        instance->engineName = vk_strdup(app->pEngineName);

        if ((app->pApplicationName && !instance->applicationName) || (app->pEngineName && !instance->engineName)) {
            free(instance->applicationName);
            free(instance->engineName);
            free(instance);
            return VK_ERROR_OUT_OF_HOST_MEMORY;
        }
    }

    *pInstance = instance;

    return VK_SUCCESS;
}

void VKAPI_CALL vkDestroyInstance(VkInstance instance, const VkAllocationCallbacks *pAllocator) {
    (void)pAllocator;

    if (!instance) return;
    vk_metal_device_destroy(instance->metalDevice);
    free(instance->applicationName);
    free(instance->engineName);
    free(instance);
}

VkResult VKAPI_CALL vkEnumerateInstanceVersion(uint32_t* pApiVersion) {
    if (!pApiVersion) return VK_ERROR_INITIALIZATION_FAILED;
    *pApiVersion = VK_API_VERSION_1_0;

    return VK_SUCCESS;
}

VkResult VKAPI_CALL vkEnumerateInstanceLayerProperties(uint32_t* pPropertyCount, VkLayerProperties* pProperties) {
    if (!pPropertyCount) return VK_ERROR_INITIALIZATION_FAILED;
    if (pProperties && *pPropertyCount > 0) return VK_ERROR_INITIALIZATION_FAILED;

    *pPropertyCount = 0;

    return VK_SUCCESS;
}

VkResult VKAPI_CALL vkEnumerateInstanceExtensionProperties(const char* pLayerName, uint32_t* pPropertyCount, VkExtensionProperties* pProperties) {
    (void)pLayerName;

    if (!pPropertyCount) return VK_ERROR_INITIALIZATION_FAILED;
    if (pProperties && *pPropertyCount > 0) return VK_ERROR_INITIALIZATION_FAILED;

    *pPropertyCount = 0;

    return VK_SUCCESS;
}
