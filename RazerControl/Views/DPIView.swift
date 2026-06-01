import SwiftUI

private let dpiPresets = [400, 800, 1600, 3200]
private let dpiStep = 50
private let dpiMin  = 100
private let dpiMax  = 20000

struct DPIView: View {
    @Environment(DeviceController.self) private var controller

    var body: some View {
        @Bindable var c = controller
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Sensitivity", systemImage: "speedometer")

            // Big value with fine −/+ steppers
            HStack(spacing: 10) {
                stepButton("minus") {
                    c.dpi = max(dpiMin, c.dpi - dpiStep)
                    controller.applyDPI()
                }

                VStack(spacing: 0) {
                    Text("\(c.dpi)")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Text("DPI")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)

                stepButton("plus") {
                    c.dpi = min(dpiMax, c.dpi + dpiStep)
                    controller.applyDPI()
                }
            }

            // Preset segments
            HStack(spacing: 0) {
                ForEach(Array(dpiPresets.enumerated()), id: \.element) { index, preset in
                    let isActive = c.dpi == preset
                    let isFirst  = index == 0
                    let isLast   = index == dpiPresets.count - 1

                    Button {
                        c.dpi = preset
                        controller.applyDPI()
                    } label: {
                        Text(preset < 1000 ? "\(preset)" : "\(preset / 1000)K")
                            .font(.callout)
                            .fontWeight(isActive ? .semibold : .regular)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(isActive ? Color.accentColor : Color.primary.opacity(0.06))
                            .foregroundStyle(isActive ? .white : .primary)
                            .overlay(alignment: .trailing) {
                                if !isLast {
                                    Rectangle().fill(Color.primary.opacity(0.1)).frame(width: 0.5)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius:     isFirst ? UI.corner : 0,
                            bottomLeadingRadius:  isFirst ? UI.corner : 0,
                            bottomTrailingRadius: isLast  ? UI.corner : 0,
                            topTrailingRadius:    isLast  ? UI.corner : 0
                        )
                    )
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: UI.corner)
                    .stroke(Color.primary.opacity(0.1), lineWidth: 0.5)
            )
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 30, height: 30)
                .background(Color.primary.opacity(0.06))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.primary.opacity(0.1), lineWidth: 0.5))
                .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
    }
}
