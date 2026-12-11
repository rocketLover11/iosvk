# iOS-VK

## Description

iOS-VK is a system to develop Vulkan applications for iOS devices (only 12.5.8 is tested as of now). This is made by me (rocketLover11).

## Build Instructions

### 1. Requirements

 - `clang`
 - `dpkg-deb`
 - `ar`
 - `tar`
 - `cmake`
 - `ninja`
 - theos
 - iOS SDK (I use 12.4 from Xcode 10)
 - `ssh`
 - `scp`
 - The phone needs `ldid` (installed automatically as a package dependency).

### 2. Clone the Repository

The Vulkan headers are a git submodule, so clone with submodules:

```
git clone --recursive https://github.com/rocketLover11/iosvk.git
```

If you already cloned without `--recursive`, run `git submodule update --init`.

### 3. Configure, Build, and Install

Configure, replacing `iphone6` with your iPhone's IP address or SSH alias:

```
cmake --preset debug -DIOSVK_PHONE_SSH_TARGET="iphone6"
```

Then build and install to your iPhone:

```
cmake --build --preset debug --target iosvk-install-phone
```

You can also run the target `iosvk-build` (build only) or `iosvk-package` (build and create the `.deb` packages), which do exactly what they say.

## Versions

Set the versions once, at the top of `CMakeLists.txt` (`IOSVK_LIB_VERSION` and `IOSVK_INFO_VERSION`). The driver version, the info app's `Info.plist` and the package versions are all generated from those two lines.