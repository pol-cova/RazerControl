import SwiftUI
import RazerKit

private let palette: [Color] = [
    Color(deviceRGBHex: "FF0000"), // red
    Color(deviceRGBHex: "FF6A00"), // orange
    Color(deviceRGBHex: "FFD500"), // yellow
    Color(deviceRGBHex: "00FF00"), // green
    Color(deviceRGBHex: "00E5FF"), // cyan
    Color(deviceRGBHex: "0066FF"), // blue
    Color(deviceRGBHex: "9D00FF"), // purple
    Color(deviceRGBHex: "FF00AA"), // pink
    Color(deviceRGBHex: "FFFFFF"), // white
]

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Lighting", systemImage: "paintpalette")

            zone("Logo", current: c.logoColor) { picked in
                c.logoColor = picked
                controller.applyColor(zone: .logo)
            }
            zone("Scroll Wheel", current: c.scrollColor) { picked in
                c.scrollColor = picked
                controller.applyColor(zone: .scroll)
            }
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
    }

    private func zone(
        _ label: String,
        current: Color,
        onPick: @escaping (Color) -> Void
    ) -> some View {
        let selectedHex = current.deviceRGBHex
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Circle()
                    .fill(current)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.white.opacity(0.2), lineWidth: 0.5))
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 7) {
                ForEach(palette, id: \.deviceRGBHex) { swatch in
                    let isSelected = swatch.deviceRGBHex == selectedHex
                    Circle()
                        .fill(swatch)
                        .frame(width: 22, height: 22)
                        .overlay(
                            Circle()
                                .stroke(Color.primary.opacity(0.15), lineWidth: 0.5)
                        )
                        .overlay(
                            // Selection ring
                            Circle()
                                .stroke(Color.primary, lineWidth: isSelected ? 2 : 0)
                                .padding(-2)
                        )
                        .contentShape(Circle())
                        .onTapGesture { onPick(swatch) }
                        .help(swatch.deviceRGBHex)
                }
            }
        }
    }
}
