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
        ZStack(alignment: .topLeading) {

            // ── Decorative layer (non-interactive) ──────────────────────
            RoundedRectangle(cornerRadius: 8)
                .fill(color.wrappedValue.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(color.wrappedValue.opacity(0.4), lineWidth: 1)
                )
                .allowsHitTesting(false)

            // Zone label + large color preview circle
            VStack(alignment: .leading, spacing: 6) {
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                Circle()
                    .fill(color.wrappedValue)
                    .frame(width: 28, height: 28)
                    .shadow(color: color.wrappedValue.opacity(0.5), radius: 3, y: 1)
                    .overlay(Circle().stroke(Color.white.opacity(0.15), lineWidth: 1))
            }
            .padding(10)
            .allowsHitTesting(false)

            // ── Invisible full-card ColorPicker trigger ──────────────────
            // The well button is overlaid across the entire card area with
            // near-zero opacity so the card itself IS the color picker tap target.
            ColorPicker("", selection: color, supportsOpacity: false)
                .labelsHidden()
                .opacity(0.011)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onChange(of: color.wrappedValue) { _, _ in
                    controller.applyColor(zone: zone)
                }
        }
        .frame(height: 74)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
