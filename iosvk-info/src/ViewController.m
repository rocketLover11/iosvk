#import "ViewController.h"
#include "vulkan/vulkan_core.h"

#import <vulkan/vulkan.h>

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

    VkApplicationInfo app = {0};
    app.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO;
    app.pApplicationName = "iOS-VK Info";
    app.applicationVersion = VK_MAKE_VERSION(1, 0, 0);
    app.pEngineName = "iosvk";
    app.engineVersion = VK_MAKE_VERSION(0, 0, 2);
    app.apiVersion = VK_API_VERSION_1_0;

    VkInstanceCreateInfo ci = {0};
    ci.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
    ci.pApplicationInfo = &app;

    VkInstance instance = NULL;
    VkResult result = vkCreateInstance(&ci, NULL, &instance);
    if (result != VK_SUCCESS) {
        [output appendFormat:@"vkCreateInstance failed: %d\n", result];
        self.informationView.text = output;
        return;
    }

    uint32_t deviceCount = 0;
    result = vkEnumeratePhysicalDevices(instance, &deviceCount, NULL);
    if (result != VK_SUCCESS || deviceCount == 0) {
        [output appendString:@"No Vulkan physical devices found.\n"];
        vkDestroyInstance(instance, NULL);
        self.informationView.text = output;
        return;
    }

    VkPhysicalDevice *devices = calloc(deviceCount, sizeof(VkPhysicalDevice));
    if (!devices) {
        [output appendString:@"Out of memory.\n"];
        vkDestroyInstance(instance, NULL);
        self.informationView.text = output;
        return;
    }

    result = vkEnumeratePhysicalDevices(instance, &deviceCount, devices);
    if (result == VK_SUCCESS) {
        for (uint32_t i = 0; i < deviceCount; ++i) {
            VkPhysicalDeviceProperties properties = {0};
            vkGetPhysicalDeviceProperties(devices[i], &properties);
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
                properties.driverVersion >> 22,
                (properties.driverVersion >> 12) & 0x3ff,
                properties.driverVersion & 0xfff,
                properties.apiVersion >> 22,
                (properties.apiVersion >> 12) & 0x3ff,
                properties.apiVersion & 0xfff
            ];
        }
    } else {
        [output appendFormat:@"Physical device enumeration failed: %d\n", result];
    }

    free(devices);
    vkDestroyInstance(instance, NULL);

    self.informationView.text = output;
}
@end