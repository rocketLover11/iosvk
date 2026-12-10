#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include "vk_metal_backend.h"

#include <stdio.h>
#include <string.h>

int vk_metal_device_create(VkMetalDevice *handle) {
    if (!handle) return 0;
    *handle = NULL;

    @autoreleasepool {
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!device) return 0;
        *handle = (__bridge_retained void*)device;
    }

    return 1;
}

void vk_metal_device_destroy(VkMetalDevice handle) {
    if (!handle) return;
    id<MTLDevice> device = (__bridge_transfer id<MTLDevice>)handle;
    (void)device;
}

size_t vk_metal_device_get_name(VkMetalDevice handle, char *buffer, size_t capacity) {
    if (!handle || !buffer || capacity == 0) return 0;
    id<MTLDevice> device = (__bridge id<MTLDevice>)handle;

    const char* name = [[device name] UTF8String];
    if (!name) return 0;

    size_t length = strlen(name);
    snprintf(buffer, capacity, "%s", name);

    return length;
}