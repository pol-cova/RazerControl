import SwiftUI
import AppKit

extension Color {
    /// Uppercase "RRGGBB" using the device RGB space (matches what we send to the mouse).
    var deviceRGBHex: String {
        guard let ns = NSColor(self).usingColorSpace(.deviceRGB) else { return "FF0000" }
        return String(format: "%02X%02X%02X",
                      Int((ns.redComponent   * 255).rounded()),
                      Int((ns.greenComponent * 255).rounded()),
                      Int((ns.blueComponent  * 255).rounded()))
    }

    init(deviceRGBHex hex: String) {
        let s = hex.replacingOccurrences(of: "#", with: "")
        guard s.count == 6, let v = UInt32(s, radix: 16) else { self = .red; return }
        self = Color(.sRGB,
                     red:   Double((v >> 16) & 0xFF) / 255,
                     green: Double((v >> 8)  & 0xFF) / 255,
                     blue:  Double(v & 0xFF) / 255)
    }
}
