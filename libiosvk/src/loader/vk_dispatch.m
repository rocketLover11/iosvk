#include "vk_dispatch.h"

#include <string.h>

typedef struct VkDispatchEntry {
    const char* name;
    PFN_vkVoidFunction function;
    unsigned scopes;
} VkDispatchEntry;

#define VK_ENTRY(fn, scopes) { #fn, (PFN_vkVoidFunction)fn, (scopes) }

#define G VK_DISPATCH_SCOPE_GLOBAL
#define I VK_DISPATCH_SCOPE_INSTANCE
#define D VK_DISPATCH_SCOPE_DEVICE

static const VkDispatchEntry kDispatchTable[] = {
    VK_ENTRY(vkCreateInstance, G),
    VK_ENTRY(vkEnumerateInstanceExtensionProperties, G),
    VK_ENTRY(vkEnumerateInstanceLayerProperties, G),
    VK_ENTRY(vkGetInstanceProcAddr, I),
    VK_ENTRY(vkGetDeviceProcAddr, I | D),
    VK_ENTRY(vkDestroyInstance, I),
    VK_ENTRY(vkEnumeratePhysicalDevices, I),
    VK_ENTRY(vkGetPhysicalDeviceProperties, I),
};

#undef G
#undef I
#undef D

PFN_vkVoidFunction vk_dispatch_lookup(const char *name, VkDispatchScope scope) {
    if (!name) return NULL;

    size_t count = sizeof(kDispatchTable) / sizeof(kDispatchTable[0]);
    for (size_t i = 0; i < count; ++i) if ((kDispatchTable[i].scopes & (unsigned)scope) && strcmp(kDispatchTable[i].name, name) == 0) return kDispatchTable[i].function;
    
    return NULL;
}

