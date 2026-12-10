#ifndef VK_DISPATCH_H
#define VK_DISPATCH_H

#include "vulkan/vulkan.h"

typedef enum VkDispatchScope {
    VK_DISPATCH_SCOPE_GLOBAL = 1 << 0,
    VK_DISPATCH_SCOPE_INSTANCE = 1 << 1,
    VK_DISPATCH_SCOPE_DEVICE = 1 << 2
} VkDispatchScope;

PFN_vkVoidFunction vk_dispatch_lookup(const char* name, VkDispatchScope scope);

#endif