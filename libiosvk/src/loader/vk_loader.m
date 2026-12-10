#include "vk_dispatch.h"

#include "vulkan/vulkan.h"
#include "vulkan/vulkan_core.h"

#define IOSVK_EXPORT __attribute__((visibility("default")))

IOSVK_EXPORT PFN_vkVoidFunction VKAPI_CALL vkGetInstanceProcAddr(VkInstance instance, const char *pName) {
    VkDispatchScope scope = instance ? VK_DISPATCH_SCOPE_INSTANCE : VK_DISPATCH_SCOPE_GLOBAL;
    return vk_dispatch_lookup(pName, scope);
}

IOSVK_EXPORT PFN_vkVoidFunction VKAPI_CALL vkGetDeviceProcAddr(VkDevice device, const char *pName) {
    if (!device) return NULL;
    return vk_dispatch_lookup(pName, VK_DISPATCH_SCOPE_DEVICE);
}