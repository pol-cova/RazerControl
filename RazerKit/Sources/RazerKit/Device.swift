import IOKit
import IOKit.hid
import Foundation

public enum DeviceError: Error {
    case notFound
    case openFailed
    case sendFailed
    case receiveFailed
    case permissionDenied
}

public enum RGBZone: UInt8 {
    case scroll = 0x01
    case logo   = 0x04
}

/// A lighting effect for one RGB zone. Static and breathing carry a color;
/// spectrum (rainbow cycle) and off are animated/handled by firmware.
public enum LightingEffect: Equatable {
    case off
    case `static`(r: UInt8, g: UInt8, b: UInt8)
    case breathing(r: UInt8, g: UInt8, b: UInt8)
    case spectrum
}

public final class Device {
    // The manager MUST be kept alive as long as we use the device.
    // Releasing the manager while the device is still open can invalidate
    // the HID connection and cause IOHIDDeviceSetReport to fail silently.
    private var hidManager: IOHIDManager?
    private var hidDevice: IOHIDDevice?

    public init() {}

    public func connect() throws {
        // IOHIDDeviceOpen for mouse/keyboard devices requires Input Monitoring permission.
        // This triggers the system permission dialog if not yet decided.
        // If denied, TCC blocks IOHIDDeviceOpen silently — surface a useful error instead.
        let access = IOHIDCheckAccess(kIOHIDRequestTypeListenEvent)
        if access == kIOHIDAccessTypeUnknown {
            IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
        } else if access == kIOHIDAccessTypeDenied {
            throw DeviceError.permissionDenied
        }

        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))

        IOHIDManagerSetDeviceMatching(manager, [
            kIOHIDVendorIDKey:  0x1532,
            kIOHIDProductIDKey: 0x0084,
        ] as CFDictionary)

        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess,
              let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>
        else { throw DeviceError.notFound }

        // The mouse enumerates 4 HID interfaces; only the one with maxFeatureReport==90
        // accepts feature reports for protocol commands.
        guard let device = devices.first(where: { d in
            (IOHIDDeviceGetProperty(d, kIOHIDMaxFeatureReportSizeKey as CFString) as? Int ?? 0) == 90
        }) else { throw DeviceError.notFound }

        guard IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess
        else { throw DeviceError.openFailed }

        hidManager = manager   // retained — must outlive hidDevice usage
        hidDevice = device
    }

    public func disconnect() {
        if let device = hidDevice {
            IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone))
            hidDevice = nil
        }
        if let manager = hidManager {
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
            hidManager = nil
        }
    }

    /// Sends a feature report to the device.
    public func send(_ report: Report) throws {
        guard let device = hidDevice else { throw DeviceError.notFound }
        var buf = report.bytes
        let result = IOHIDDeviceSetReport(device, kIOHIDReportTypeFeature, 0, &buf, buf.count)
        guard result == kIOReturnSuccess else {
            print("RazerKit: IOHIDDeviceSetReport returned 0x\(String(UInt32(bitPattern: result), radix: 16))")
            throw DeviceError.sendFailed
        }
    }

    /// Sends a feature report, waits 300ms for the device to process it, then reads the response.
    public func request(_ report: Report) throws -> [UInt8] {
        try send(report)
        Thread.sleep(forTimeInterval: 0.3)

        guard let device = hidDevice else { throw DeviceError.notFound }
        var response = [UInt8](repeating: 0, count: 90)
        var responseLen = CFIndex(90)
        let result = IOHIDDeviceGetReport(device, kIOHIDReportTypeFeature, 0, &response, &responseLen)
        guard result == kIOReturnSuccess else {
            print("RazerKit: IOHIDDeviceGetReport returned 0x\(String(UInt32(bitPattern: result), radix: 16))")
            throw DeviceError.receiveFailed
        }
        return response
    }
}
