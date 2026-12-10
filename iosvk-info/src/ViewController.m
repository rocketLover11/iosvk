#import "ViewController.h"

#import <vulkan/vulkan.h>

#include <dlfcn.h>
#include <stdlib.h>

@interface ViewController ()
@property (strong, nonatomic) UITextView* informationView;
@end

@implementation ViewController
- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor whiteColor];

    UILabel* title = [[UILabel alloc] init];
    title.text = @"iOS-VK Info";
    title.font = [UIFont boldSystemFontOfSize:30];
    title.translatesAutoresizingMaskIntoConstraints = NO;

    [self.view addSubview:title];

    self.informationView = [[UITextView alloc] init];
    self.informationView.editable = NO;
    self.informationView.font = [UIFont monospacedDigitSystemFontOfSize:14 weight:UIFontWeightRegular];
    self.informationView.translatesAutoresizingMaskIntoConstraints = NO;

    [self.view addSubview:self.informationView];

    [NSLayoutConstraint activateConstraints:@[
        [title.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:20],
        [title.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.informationView.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:20],
        [self.informationView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.informationView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.informationView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor]
    ]];

    [self loadVulkanInformation];
}

- (void)loadVulkanInformation {
    NSMutableString* output = [NSMutableString string];

    static const char* kLibraryPath = "/usr/lib/libiosvk.dylib";
    void* library = dlopen(kLibraryPath, RTLD_NOW | RTLD_LOCAL);
    if (!library) {
        [output appendFormat:@"Could not load %s\n%s\n", kLibraryPath, dlerror()];
        self.informationView.text = output;
        return;
    }

    [output appendFormat:@"Loaded %s\n\n", kLibraryPath];
    [self appendInformationFromLibrary:library to:output];
    self.informationView.text = output;

    dlclose(library);
}

- (void)appendInformationFromLibrary:(void*)library to:(NSMutableString*)output {
    PFN_vkGetInstanceProcAddr getInstanceProcAddr = (PFN_vkGetInstanceProcAddr)dlsym(library, "vkGetInstanceProcAddr");
    if (!getInstanceProcAddr) {
        [output appendString:@"vkGetInstanceProcAddr not found in library.\n"];
        return;
    }

    PFN_vkCreateInstance createInstance = (PFN_vkCreateInstance)getInstanceProcAddr(NULL, "vkCreateInstance");
    if (!createInstance) {
        [output appendString:@"vkCreateInstance not available.\n"];
        return;
    }

    VkApplicationInfo app = {0};
    app.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO;
    app.pApplicationName = "iOS-VK Info";
    app.applicationVersion = VK_MAKE_API_VERSION(0, 1, 0, 0);
    app.pEngineName = "iosvk";
    app.engineVersion = VK_MAKE_API_VERSION(0, 0, 0, 2);
    app.apiVersion = VK_API_VERSION_1_0;

    VkInstanceCreateInfo ci = {0};
    ci.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
    ci.pApplicationInfo = &app;

    VkInstance instance = NULL;
    VkResult result = createInstance(&ci, NULL, &instance);
    if (result != VK_SUCCESS) {
        [output appendFormat:@"vkCreateInstance failed: %d\n", result];
        return;
    }

    PFN_vkDestroyInstance destroyInstance = (PFN_vkDestroyInstance)getInstanceProcAddr(instance, "vkDestroyInstance");
    PFN_vkEnumeratePhysicalDevices enumerateDevices = (PFN_vkEnumeratePhysicalDevices)getInstanceProcAddr(instance, "vkEnumeratePhysicalDevices");
    PFN_vkGetPhysicalDeviceProperties getProperties = (PFN_vkGetPhysicalDeviceProperties)getInstanceProcAddr(instance, "vkGetPhysicalDeviceProperties");

    if (!destroyInstance) {
        [output appendString:@"vkDestroyInstance not available (instance leaked).\n"];
        return;
    }
    if (!enumerateDevices || !getProperties) {
        [output appendString:@"Required instance functions are missing.\n"];
        destroyInstance(instance, NULL);
        return;
    }

    uint32_t deviceCount = 0;
    result = enumerateDevices(instance, &deviceCount, NULL);
    if (result != VK_SUCCESS || deviceCount == 0) {
        [output appendString:@"No Vulkan physical devices found.\n"];
        destroyInstance(instance, NULL);
        return;
    }

    VkPhysicalDevice* devices = calloc(deviceCount, sizeof(VkPhysicalDevice));
    if (!devices) {
        [output appendString:@"Out of memory.\n"];
        destroyInstance(instance, NULL);
        return;
    }

    result = enumerateDevices(instance, &deviceCount, devices);
    if (result == VK_SUCCESS) {
        for (uint32_t i = 0; i < deviceCount; ++i) {
            VkPhysicalDeviceProperties properties = {0};
            getProperties(devices[i], &properties);
            [output appendFormat:
                @"GPU %u\n"
                @"-------------------------\n"
                @"Name: %s\n"
                @"Vendor ID: 0x%04X\n"
                @"Device ID: 0x%04X\n"
                @"Driver Version: %u.%u.%u\n"
                @"Vulkan API: %u.%u.%u\n\n",
                i,
                properties.deviceName,
                properties.vendorID,
                properties.deviceID,
                VK_API_VERSION_MAJOR(properties.driverVersion),
                VK_API_VERSION_MINOR(properties.driverVersion),
                VK_API_VERSION_PATCH(properties.driverVersion),
                VK_API_VERSION_MAJOR(properties.apiVersion),
                VK_API_VERSION_MINOR(properties.apiVersion),
                VK_API_VERSION_PATCH(properties.apiVersion)
            ];
        }
    } else {
        [output appendFormat:@"Physical device enumeration failed: %d\n", result];
    }

    free(devices);
    destroyInstance(instance, NULL);
}
@end