import SwiftUI
import RazerKit

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Lighting", systemImage: "paintpalette")

            HStack(spacing: 8) {
                zoneCard("Logo", color: $c.logoColor, zone: .logo)
                zoneCard("Scroll Wheel", color: $c.scrollColor, zone: .scroll)
            }
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
    }

    private func zoneCard(
        _ label: String,
        color: Binding<Color>,
        zone: RGBZone
    ) -> some View {
        VStack(spacing: 8) {
            // Large preview swatch that doubles as the color picker
            ColorPicker(selection: color, supportsOpacity: false) {
                EmptyView()
            }
            .labelsHidden()
            .scaleEffect(1.6)
            .frame(height: 30)
            .onChange(of: color.wrappedValue) { _, _ in
                controller.applyColor(zone: zone)
            }

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: UI.corner)
                .fill(color.wrappedValue.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: UI.corner)
                .stroke(color.wrappedValue.opacity(0.35), lineWidth: 1)
        )
    }
}
