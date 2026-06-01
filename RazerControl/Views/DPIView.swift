import SwiftUI

private let dpiPresets = [400, 800, 1600, 3200]
private let dpiStep    = 50
private let dpiMin     = 100
private let dpiMax     = 20000

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 8) {

            // DPI value + fine-step buttons
            HStack(alignment: .center) {
                Text("DPI")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)

                Spacer()

                // − step button
                stepButton(symbol: "minus") {
                    c.dpi = max(dpiMin, c.dpi - dpiStep)
                    controller.applyDPI()
                }

                Text("\(c.dpi)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .frame(minWidth: 44, alignment: .center)
                    .contentTransition(.numericText())

                // + step button
                stepButton(symbol: "plus") {
                    c.dpi = min(dpiMax, c.dpi + dpiStep)
                    controller.applyDPI()
                }
            }

            // Preset segment row
            HStack(spacing: 0) {
                ForEach(Array(dpiPresets.enumerated()), id: \.element) { index, preset in
                    let isActive = c.dpi == preset
                    let label    = preset < 1000 ? "\(preset)" : "\(preset / 1000)K"
                    let isFirst  = index == 0
                    let isLast   = index == dpiPresets.count - 1

                    Button {
                        c.dpi = preset
                        controller.applyDPI()
                    } label: {
                        Text(label)
                            .font(.callout)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(isActive ? Color.accentColor : Color.primary.opacity(0.07))
                            .foregroundStyle(isActive ? Color.white : Color.primary)
                            .overlay(alignment: .trailing) {
                                if !isLast {
                                    Rectangle()
                                        .fill(Color.primary.opacity(0.12))
                                        .frame(width: 0.5)
                                }
                            }
                    }
                    .buttonStyle(.plain)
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
                    .stroke(Color.primary.opacity(0.12), lineWidth: 0.5)
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private func stepButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.caption)
                .fontWeight(.medium)
                .frame(width: 22, height: 22)
                .background(Color.primary.opacity(0.07))
                .clipShape(Circle())
                .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
    }
}
