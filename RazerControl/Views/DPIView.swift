import SwiftUI

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("DPI")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(c.dpi)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(
                value: Binding(
                    get: { Double(c.dpi) },
                    set: { c.dpi = Int($0) }
                ),
                in: 100...20000,
                step: 50,
                onEditingChanged: { editing in
                    if !editing { controller.applyDPI() }
                }
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}
