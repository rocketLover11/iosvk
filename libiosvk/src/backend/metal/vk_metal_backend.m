#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include "vk_metal_backend.h"

#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef mach_port_t io_object_t;
typedef io_object_t io_service_t;
typedef io_object_t io_registry_entry_t;
typedef uint32_t IOOptionBits;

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

static uint32_t vk_metal_read_ios_chip_id(void) {
    static uint32_t cachedChipId = 0;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        void* iokit = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_LAZY);
        if (!iokit) return;

        mach_port_t* masterPortPtr = (mach_port_t*)dlsym(iokit, "kIOMasterPortDefault");
        CFMutableDictionaryRef (*matchingFn)(const char*) = (CFMutableDictionaryRef (*)(const char*))dlsym(iokit, "IOServiceMatching");
        io_service_t (*getMatchingFn)(mach_port_t, CFDictionaryRef) = (io_service_t (*)(mach_port_t, CFDictionaryRef))dlsym(iokit, "IOServiceGetMatchingService");
        CFTypeRef (*createPropFn)(io_registry_entry_t, CFStringRef, CFAllocatorRef, IOOptionBits) = (CFTypeRef (*)(io_registry_entry_t, CFStringRef, CFAllocatorRef, IOOptionBits))dlsym(iokit, "IORegistryEntryCreateCFProperty");
        kern_return_t (*releaseFn)(io_object_t) = (kern_return_t (*)(io_object_t))dlsym(iokit, "IOObjectRelease");

        if (!masterPortPtr || !matchingFn || !getMatchingFn || !createPropFn || !releaseFn) {
            dlclose(iokit);
            return;
        }

        CFMutableDictionaryRef matching = matchingFn("IOPlatformExpertDevice");
        if (matching) {
            io_service_t platform = getMatchingFn(*masterPortPtr, matching);
            if (platform) {
                CFTypeRef prop = createPropFn(platform, CFSTR("chip-id"), kCFAllocatorDefault, 0);
                if (prop) {
                    if (CFGetTypeID(prop) == CFDataGetTypeID()) {
                        CFDataRef data = (CFDataRef)prop;
                        if (CFDataGetLength(data) >= (CFIndex)sizeof(uint32_t)) {
                            uint32_t raw = 0;
                            memcpy(&raw, CFDataGetBytePtr(data), sizeof(uint32_t));
                            cachedChipId = CFSwapInt32LittleToHost(raw);
                        }
                    } else if (CFGetTypeID(prop) == CFNumberGetTypeID()) {
                        CFNumberGetValue((CFNumberRef)prop, kCFNumberSInt32Type, &cachedChipId);
                    }
                    CFRelease(prop);
                }
                releaseFn(platform);
            }
        }

        dlclose(iokit);
    });

    return cachedChipId;
}

void vk_metal_device_get_ids(VkMetalDevice handle, uint32_t *vendorId, uint32_t *deviceId) {
    if (!handle) {
        if (vendorId) *vendorId = 0;
        if (deviceId) *deviceId = 0;
        return;
    }

    @autoreleasepool {
        id<MTLDevice> device = (__bridge id<MTLDevice>)handle;
        if (vendorId) *vendorId = 0x106B;

        uint32_t realId = vk_metal_read_ios_chip_id();
        if (realId == 0) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
            if (@available(iOS 12.0, *)) {
                if ([device supportsFeatureSet:MTLFeatureSet_iOS_GPUFamily5_v1]) realId = 0x8020;
            }
            if (realId == 0 && @available(iOS 11.0, *)) {
                if ([device supportsFeatureSet:MTLFeatureSet_iOS_GPUFamily4_v1]) realId = 0x8015;
            }
            if (realId == 0 && @available(iOS 9.0, *)) {
                if ([device supportsFeatureSet:MTLFeatureSet_iOS_GPUFamily3_v1]) realId = 0x8010;
            }
            if (realId == 0) {
                if ([device supportsFeatureSet:MTLFeatureSet_iOS_GPUFamily2_v1]) realId = 0x7000;
                else if ([device supportsFeatureSet:MTLFeatureSet_iOS_GPUFamily1_v1]) realId = 0x8960;
                else realId = 0x0001;
            }
#pragma clang diagnostic pop
        }

        if (deviceId) *deviceId = realId;
    }
}

VkMetalDeviceType vk_metal_device_get_type(VkMetalDevice handle) {
    if (!handle) return VK_METAL_DEVICE_TYPE_UNKNOWN;
    return VK_METAL_DEVICE_TYPE_INTEGRATED;
}