import SwiftUI
import RazerKit

struct LightingView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 6) {
            Text("Lighting")
                .font(.subheadline)
                .fontWeight(.medium)
            HStack {
                Text("Logo")
                    .foregroundStyle(.secondary)
                Spacer()
                ColorPicker("", selection: $c.logoColor, supportsOpacity: false)
                    .labelsHidden()
                    .onChange(of: c.logoColor) { _, _ in
                        controller.applyColor(zone: .logo)
                    }
            }
            HStack {
                Text("Scroll Wheel")
                    .foregroundStyle(.secondary)
                Spacer()
                ColorPicker("", selection: $c.scrollColor, supportsOpacity: false)
                    .labelsHidden()
                    .onChange(of: c.scrollColor) { _, _ in
                        controller.applyColor(zone: .scroll)
                    }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
