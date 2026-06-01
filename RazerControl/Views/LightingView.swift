import SwiftUI
import RazerKit

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 10) {
            Text("Lighting")
                .font(.subheadline)
                .fontWeight(.medium)

            zoneRow(
                label: "Logo",
                color: $c.logoColor,
                onCommit: { controller.applyColor(zone: .logo) }
            )
            zoneRow(
                label: "Scroll Wheel",
                color: $c.scrollColor,
                onCommit: { controller.applyColor(zone: .scroll) }
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func zoneRow(
        label: String,
        color: Binding<Color>,
        onCommit: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 8) {
            // Filled circle showing the current color at a glance
            Circle()
                .fill(color.wrappedValue)
                .frame(width: 14, height: 14)
                .overlay(Circle().stroke(Color.primary.opacity(0.15), lineWidth: 0.5))

            Text(label)
                .foregroundStyle(.primary)

            Spacer()

            ColorPicker("", selection: color, supportsOpacity: false)
                .labelsHidden()
                .onChange(of: color.wrappedValue) { _, _ in onCommit() }
        }
    }
}
