import SwiftUI

private let dpiPresets = [400, 800, 1600, 3200]

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 8) {

            // Label + live readout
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

            // Custom segment row.
            // Picker(.segmented) renders as a floating checkmark in MenuBarExtra
            // popovers on macOS 26 — using explicit Button styling instead.
            HStack(spacing: 0) {
                ForEach(Array(dpiPresets.enumerated()), id: \.element) { index, preset in
                    let isActive = c.dpi == preset
                    let label = preset < 1000 ? "\(preset)" : "\(preset / 1000)K"
                    let isFirst = index == 0
                    let isLast  = index == dpiPresets.count - 1

                    Button {
                        c.dpi = preset
                        controller.applyDPI()
                    } label: {
                        Text(label)
                            .font(.callout)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(
                                isActive
                                    ? Color.accentColor
                                    : Color.primary.opacity(0.08)
                            )
                            .foregroundStyle(isActive ? Color.white : Color.primary)
                            // Left/right border separators between segments
                            .overlay(alignment: .trailing) {
                                if !isLast {
                                    Rectangle()
                                        .fill(Color.primary.opacity(0.15))
                                        .frame(width: 0.5)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    // Clip each button to its corner of the rounded rect
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius:     isFirst ? 6 : 0,
                            bottomLeadingRadius:  isFirst ? 6 : 0,
                            bottomTrailingRadius: isLast  ? 6 : 0,
                            topTrailingRadius:    isLast  ? 6 : 0
                        )
                    )
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.primary.opacity(0.15), lineWidth: 0.5)
            )

            // Slider for fine-grained control between presets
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
