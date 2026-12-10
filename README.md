
# iOS-VK

## Description

iOS-VK is a system to develop Vulkan applications for iOS devices (only 12.5.8 is tested as of now). This is made by me (rocketLover11)

## Build Instructions

To build iOS-VK, install clang, dpkg, theos, and an iOS SDK. Then run `cmake --preset debug -DIOSVK_PHONE_SSH_TARGET="iphone6"`. Replace iphone6 with your iPhone's IP address or SSH alias. Then, run `cmake --build --preset debug --target iosvk-install-phone` to install to your iPhone. You could also run the target `iosvk-build` or `iosvk-package` which do exactly what they say.