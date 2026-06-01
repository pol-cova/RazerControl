import SwiftUI
import RazerKit

@Observable
final class DeviceController {
    var dpi: Int = 800
    var logoColor: Color = .red
    var scrollColor: Color = .red
    var firmware: String = ""
    var isConnected: Bool = false
    var permissionDenied: Bool = false

    private let device = Device()

    init() {
        reconnect()
    }

    func reconnect() {
        isConnected = false
        permissionDenied = false
        device.disconnect()
        do {
            try device.connect()
            isConnected = true
            firmware = (try? device.getFirmware()) ?? ""
            // Sync current UI state → device immediately on connect so the
            // mouse reflects the app's values without requiring a manual change.
            applyDPI()
            applyColor(zone: .logo)
            applyColor(zone: .scroll)
        } catch DeviceError.permissionDenied {
            print("RazerControl: Input Monitoring permission denied")
            permissionDenied = true
        } catch {
            print("RazerControl: device not found — \(error)")
        }
    }

    func applyDPI() {
        do {
            try device.setDPI(dpi)
        } catch {
            print("RazerControl: setDPI failed — \(error)")
        }
    }

    func applyColor(zone: RGBZone) {
        let source = zone == .logo ? logoColor : scrollColor
        let (r, g, b) = rgbBytes(from: source)
        do {
            try device.setStaticColor((r: r, g: g, b: b), zone: zone)
        } catch {
            print("RazerControl: setStaticColor failed — \(error)")
        }
    }

    private func rgbBytes(from color: Color) -> (r: UInt8, g: UInt8, b: UInt8) {
        guard let ns = NSColor(color).usingColorSpace(.deviceRGB) else {
            return (0, 0, 0)
        }
        return (
            UInt8(max(0, min(255, ns.redComponent   * 255))),
            UInt8(max(0, min(255, ns.greenComponent * 255))),
            UInt8(max(0, min(255, ns.blueComponent  * 255)))
        )
    }
}
