import SwiftUI
import RazerKit

@Observable
final class DeviceController {
    var dpi: Int = 800
    var logoColor: Color = .red { didSet { save(logoColor, "logoColor") } }
    var scrollColor: Color = .red { didSet { save(scrollColor, "scrollColor") } }
    var firmware: String = ""
    var isConnected: Bool = false
    var permissionDenied: Bool = false

    private let device = Device()

    init() {
        // Restore persisted colors before connecting.
        if let l = UserDefaults.standard.string(forKey: "logoColor") {
            logoColor = Color(deviceRGBHex: l)
        }
        if let s = UserDefaults.standard.string(forKey: "scrollColor") {
            scrollColor = Color(deviceRGBHex: s)
        }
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

            // Read the device's ACTUAL DPI rather than forcing a default —
            // otherwise opening the app would reset the user's DPI to 800.
            if let actual = try? device.getDPI(), actual >= 100 {
                dpi = actual
            }

            // Colors can't be read back from the device, so re-apply the
            // user's persisted choice to keep the UI and hardware in sync.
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

    // MARK: — Helpers

    private func save(_ color: Color, _ key: String) {
        UserDefaults.standard.set(color.deviceRGBHex, forKey: key)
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
