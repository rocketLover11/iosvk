import CVulkan
import Foundation

public struct Version: Comparable, CustomStringConvertible {
    public let rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public init(_ major: UInt32, _ minor: UInt32, _ patch: UInt32 = 0) {
        self.rawValue = (major << 22) | (minor << 12) | patch
    }

    public var major: UInt32 { return (rawValue >> 22) & 0x7F }
    public var minor: UInt32 { return (rawValue >> 12) & 0x3FF }
    public var patch: UInt32 { return rawValue & 0xFFF }

    public static let vulkan1_0 = Version(1, 0, 0)

    public var description: String { return "\(major).\(minor).\(patch)" }

    public static func < (lhs: Version, rhs: Version) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }
}

public enum IOSVKError : Error, CustomStringConvertible {
    case libraryNotLoaded(path: String, reason: String)
    case functionNotFound(String)
    case vulkan(function: String, code: Int32)

    public var description: String {
        switch self {
        case let .libraryNotLoaded(path, reason):
            return "Could not load \(path): \(reason)"
        case let .functionNotFound(name):
            return "The driver does not implement \(name)"
        case let .vulkan(function, code):
            return "\(function) failed: \(IOSVKError.resultName(code)) (\(code))"
        }
    }

    static func resultName(_ code: Int32) -> String {
        switch code {
        case VK_SUCCESS.rawValue: return "VK_SUCCESS"
        case VK_INCOMPLETE.rawValue: return "VK_INCOMPLETE"
        case VK_ERROR_OUT_OF_HOST_MEMORY.rawValue: return "VK_ERROR_OUT_OF_HOST_MEMORY"
        case VK_ERROR_OUT_OF_DEVICE_MEMORY.rawValue: return "VK_ERROR_OUT_OF_DEVICE_MEMORY"
        case VK_ERROR_INITIALIZATION_FAILED.rawValue: return "VK_ERROR_INITIALIZATION_FAILED"
        case VK_ERROR_LAYER_NOT_PRESENT.rawValue: return "VK_ERROR_LAYER_NOT_PRESENT"
        case VK_ERROR_EXTENSION_NOT_PRESENT.rawValue: return "VK_ERROR_EXTENSION_NOT_PRESENT"
        case VK_ERROR_INCOMPATIBLE_DRIVER.rawValue: return "VK_ERROR_INCOMPATIBLE_DRIVER"
        default: return "unknown result"
        }
    }
}

private func check(_ result: VkResult, _ function: String) throws {
    guard result == VK_SUCCESS else {
        throw IOSVKError.vulkan(function: function, code: result.rawValue)
    }
}

private func withOptionalCString<R>(_ string: String?, _ body: (UnsafePointer<CChar>?) -> R) -> R {
    if let string = string {
        return string.withCString { body($0) }
    }
    return body(nil)
}

public final class Driver {
    public static let defaultPath = "/usr/lib/libiosvk.dylib"

    public static var isInstalled: Bool {
        return FileManager.default.fileExists(atPath: defaultPath)
    }

    public let path: String

    private let handle: UnsafeMutableRawPointer
    private let getInstanceProcAddr: PFN_vkGetInstanceProcAddr

    public init(path: String = Driver.defaultPath) throws {
        guard let handle = dlopen(path, RTLD_NOW | RTLD_LOCAL) else {
            let reason = dlerror().map { String(cString: $0) } ?? "unknown error"
            throw IOSVKError.libraryNotLoaded(path: path, reason: reason)
        }
        guard let symbol = dlsym(handle, "vkGetInstanceProcAddr") else {
            dlclose(handle)
            throw IOSVKError.functionNotFound("vkGetInstanceProcAddr")
        }

        self.path = path
        self.handle = handle
        self.getInstanceProcAddr = unsafeBitCast(symbol, to: PFN_vkGetInstanceProcAddr.self)
    }

    deinit {
        dlclose(handle)
    }

    fileprivate func function<T>(_ name: String, instance: VkInstance? = nil, as type: T.Type) throws -> T {
        guard let pointer = getInstanceProcAddr(instance, name) else {
            throw IOSVKError.functionNotFound(name)
        }
        return unsafeBitCast(pointer, to: T.self)
    }
}

public final class Instance {
    public let driver: Driver

    fileprivate let handle: VkInstance
    private let destroyInstance: PFN_vkDestroyInstance
    fileprivate let enumeratePhysicalDevices: PFN_vkEnumeratePhysicalDevices
    fileprivate let getPhysicalDeviceProperties: PFN_vkGetPhysicalDeviceProperties

    public init(driver: Driver? = nil, applicationName: String? = nil, applicationVersion: Version = Version(1, 0, 0), engineName: String? = nil, engineVersion: Version = Version(1, 0, 0)) throws {
        let driver = try driver ?? Driver()
        let createInstance = try driver.function("vkCreateInstance", as: PFN_vkCreateInstance.self)

        var created: VkInstance? = nil
        let result: VkResult = withOptionalCString(applicationName) {
            (appName: UnsafePointer<CChar>?) -> VkResult in return withOptionalCString(engineName) {
                (engineName: UnsafePointer<CChar>?) -> VkResult in
                    var app = VkApplicationInfo()
                    app.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO
                    app.pApplicationName = appName
                    app.applicationVersion = applicationVersion.rawValue
                    app.pEngineName = engineName
                    app.engineVersion = engineVersion.rawValue
                    app.apiVersion = Version.vulkan1_0.rawValue

                    return withUnsafePointer(to: &app) {
                        (appPointer: UnsafePointer<VkApplicationInfo>) -> VkResult in
                            var info = VkInstanceCreateInfo()
                            info.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO
                            info.pApplicationInfo = appPointer
                            return createInstance(&info, nil, &created)
                    }
            }
        }
        try check(result, "vkCreateInstance")
        guard let instance = created else {
            throw IOSVKError.vulkan(function: "vkCreateInstance", code: VK_ERROR_INITIALIZATION_FAILED.rawValue)
        }

        guard let destroy = try? driver.function("vkDestroyInstance", instance: instance, as: PFN_vkDestroyInstance.self) else {
            throw IOSVKError.functionNotFound("vkDestroyInstance")
        }
        do {
            self.enumeratePhysicalDevices = try driver.function("vkEnumeratePhysicalDevices", instance: instance, as: PFN_vkEnumeratePhysicalDevices.self)
            self.getPhysicalDeviceProperties = try driver.function("vkGetPhysicalDeviceProperties", instance: instance, as: PFN_vkGetPhysicalDeviceProperties.self)
        } catch {
            destroy(instance, nil)
            throw error
        }

        self.driver = driver
        self.handle = instance
        self.destroyInstance = destroy
    }

    deinit {
        destroyInstance(handle, nil)
    }

    public func physicalDevices() throws -> [PhysicalDevice] {
        while true {
            var count: UInt32 = 0
            try check(enumeratePhysicalDevices(handle, &count, nil), "vkEnumeratePhysicalDevices")

            var handles = [VkPhysicalDevice?](repeating: nil, count: Int(count))
            let result = handles.withUnsafeMutableBufferPointer { buffer in return enumeratePhysicalDevices(handle, &count, buffer.baseAddress) }
            if result == VK_INCOMPLETE { continue }
            try check(result, "vkEnumeratePhysicalDevices")

            return handles.prefix(Int(count)).compactMap { $0 }.map {
                PhysicalDevice(instance: self, handle: $0)
            }
        }
    }
}

public enum PhysicalDeviceType: CustomStringConvertible {
    case other, integratedGPU, discreteGPU, virtualGPU, cpu
    case unknown(UInt32)
 
    init(_ raw: VkPhysicalDeviceType) {
        switch raw {
        case VK_PHYSICAL_DEVICE_TYPE_OTHER: self = .other
        case VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU: self = .integratedGPU
        case VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU: self = .discreteGPU
        case VK_PHYSICAL_DEVICE_TYPE_VIRTUAL_GPU: self = .virtualGPU
        case VK_PHYSICAL_DEVICE_TYPE_CPU: self = .cpu
        default: self = .unknown(raw.rawValue)
        }
    }
 
    public var description: String {
        switch self {
        case .other: return "other"
        case .integratedGPU: return "integrated GPU"
        case .discreteGPU: return "discrete GPU"
        case .virtualGPU: return "virtual GPU"
        case .cpu: return "CPU"
        case let .unknown(value): return "unknown (\(value))"
        }
    }
}
 
public struct PhysicalDeviceProperties {
    public let name: String
    public let apiVersion: Version
    public let driverVersion: Version
    public let vendorID: UInt32
    public let deviceID: UInt32
    public let deviceType: PhysicalDeviceType
}
 
public struct PhysicalDevice {
    public let instance: Instance
    fileprivate let handle: VkPhysicalDevice
 
    init(instance: Instance, handle: VkPhysicalDevice) {
        self.instance = instance
        self.handle = handle
    }
 
    public var name: String { return properties.name }
 
    public var properties: PhysicalDeviceProperties {
        var raw = VkPhysicalDeviceProperties()
        instance.getPhysicalDeviceProperties(handle, &raw)
 
        let name = withUnsafeBytes(of: &raw.deviceName) { (bytes: UnsafeRawBufferPointer) -> String in
            let characters = bytes.bindMemory(to: CChar.self)
            return String(cString: characters.baseAddress!)
        }
 
        return PhysicalDeviceProperties(
            name: name,
            apiVersion: Version(rawValue: raw.apiVersion),
            driverVersion: Version(rawValue: raw.driverVersion),
            vendorID: raw.vendorID,
            deviceID: raw.deviceID,
            deviceType: PhysicalDeviceType(raw.deviceType)
        )
    }
}