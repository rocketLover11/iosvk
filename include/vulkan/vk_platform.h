#ifndef VK_PLATFORM_H_
#define VK_PLATFORM_H_

#include <stddef.h>
#include <stdint.h>

#if defined(__cplusplus)
#define VKAPI_ATTR
#define VKAPI_CALL
#define VKAPI_PTR VKAPI_CALL
#else
#define VKAPI_ATTR
#define VKAPI_CALL
#define VKAPI_PTR
#endif

#endif