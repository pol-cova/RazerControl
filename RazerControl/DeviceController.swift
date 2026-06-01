import SwiftUI
import RazerKit

/// UI-level lighting effect kind (color stored separately so it survives
/// switching to a colorless effect like Spectrum).
enum EffectKind: String, CaseIterable, Identifiable, Codable {
    case `static`, breathing, spectrum, off
    var id: String { rawValue }
    var label: String {
        switch self {
        case .static:    return "Static"
        case .breathing: return "Breathe"
        case .spectrum:  return "Cycle"
        case .off:       return "Off"
        }
    }
    var needsColor: Bool { self == .static || self == .breathing }
}

@Observable
final class DeviceController {
    var dpi: Int = 800

    var logoEffect: EffectKind = .static
    var logoColor: Color = .red
    var scrollEffect: EffectKind = .static
    var scrollColor: Color = .red
    var syncZones: Bool = false

    var firmware: String = ""
    var isConnected: Bool = false
    var permissionDenied: Bool = false

    private let device = Device()

    init() {
        let d = UserDefaults.standard
        if let h = d.string(forKey: "logoColor")   { logoColor = Color(deviceRGBHex: h) }
        if let h = d.string(forKey: "scrollColor") { scrollColor = Color(deviceRGBHex: h) }
        if let e = d.string(forKey: "logoEffect"),   let k = EffectKind(rawValue: e) { logoEffect = k }
        if let e = d.string(forKey: "scrollEffect"), let k = EffectKind(rawValue: e) { scrollEffect = k }
        syncZones = d.bool(forKey: "syncZones")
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
            if let actual = try? device.getDPI(), actual >= 100 {
                dpi = actual
            }
            applyLighting()
        } catch DeviceError.permissionDenied {
            print("RazerControl: Input Monitoring permission denied")
            permissionDenied = true
        } catch {
            print("RazerControl: device not found — \(error)")
        }
    }

    func applyDPI() {
        try? device.setDPI(dpi)
    }

    // MARK: — Lighting

    /// Change the effect for a zone (mirrors to both when synced) and apply.
    func setEffect(_ kind: EffectKind, zone: RGBZone) {
        if zone == .logo || syncZones { logoEffect = kind }
        if zone == .scroll || syncZones { scrollEffect = kind }
        applyLighting()
        persistLighting()
    }

    /// Change the color for a zone (mirrors to both when synced) and apply.
    func setColor(_ color: Color, zone: RGBZone) {
        if zone == .logo || syncZones { logoColor = color }
        if zone == .scroll || syncZones { scrollColor = color }
        applyLighting()
        persistLighting()
    }

    func setSync(_ on: Bool) {
        syncZones = on
        if on {
            // Adopt the logo zone's settings for both.
            scrollEffect = logoEffect
            scrollColor = logoColor
            applyLighting()
        }
        persistLighting()
    }

    /// Push both zones' current effect+color to the device.
    func applyLighting() {
        push(zone: .logo, kind: logoEffect, color: logoColor)
        push(zone: .scroll, kind: scrollEffect, color: scrollColor)
    }

    private func push(zone: RGBZone, kind: EffectKind, color: Color) {
        let (r, g, b) = rgbBytes(from: color)
        let effect: LightingEffect
        switch kind {
        case .static:    effect = .static(r: r, g: g, b: b)
        case .breathing: effect = .breathing(r: r, g: g, b: b)
        case .spectrum:  effect = .spectrum
        case .off:       effect = .off
        }
        try? device.setEffect(effect, zone: zone)
    }

    // MARK: — Persistence

    private func persistLighting() {
        let d = UserDefaults.standard
        d.set(logoColor.deviceRGBHex, forKey: "logoColor")
        d.set(scrollColor.deviceRGBHex, forKey: "scrollColor")
        d.set(logoEffect.rawValue, forKey: "logoEffect")
        d.set(scrollEffect.rawValue, forKey: "scrollEffect")
        d.set(syncZones, forKey: "syncZones")
    }

    private func rgbBytes(from color: Color) -> (r: UInt8, g: UInt8, b: UInt8) {
        guard let ns = NSColor(color).usingColorSpace(.deviceRGB) else { return (0, 0, 0) }
        return (
            UInt8(max(0, min(255, ns.redComponent   * 255))),
            UInt8(max(0, min(255, ns.greenComponent * 255))),
            UInt8(max(0, min(255, ns.blueComponent  * 255)))
        )
    }
}
