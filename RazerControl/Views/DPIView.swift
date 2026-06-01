import SwiftUI

private let dpiPresets = [400, 800, 1600, 3200]

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 8) {

            // Label + live value
            HStack(alignment: .firstTextBaseline) {
                Text("DPI")
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(c.dpi)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }

            // Preset chips — highlighted when the current DPI matches
            HStack(spacing: 6) {
                ForEach(dpiPresets, id: \.self) { preset in
                    Button {
                        c.dpi = preset
                        controller.applyDPI()
                    } label: {
                        Text(preset < 1000 ? "\(preset)" : "\(preset / 1000)K")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(c.dpi == preset ? Color.accentColor : nil)
                    .controlSize(.small)
                }
            }

            // Slider for fine-grained control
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
            .tint(.accentColor)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}
