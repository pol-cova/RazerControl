import SwiftUI
import RazerKit

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 8) {
            Text("Lighting")
                .font(.subheadline)
                .fontWeight(.medium)

            HStack(spacing: 8) {
                colorCard(label: "Logo",   color: $c.logoColor,   zone: .logo)
                colorCard(label: "Scroll", color: $c.scrollColor, zone: .scroll)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func colorCard(
        label: String,
        color: Binding<Color>,
        zone: RGBZone
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)

            // ColorPicker well — system control, opens NSColorPanel
            ColorPicker("", selection: color, supportsOpacity: false)
                .labelsHidden()
                .scaleEffect(1.2)   // slightly larger tap target
                .frame(height: 26)
                .onChange(of: color.wrappedValue) { _, _ in
                    controller.applyColor(zone: zone)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        // Card tint adapts to the current zone color
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.wrappedValue.opacity(0.18))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(color.wrappedValue.opacity(0.35), lineWidth: 1)
        )
    }
}
