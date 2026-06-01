import SwiftUI

struct ButtonsView: View {
    @Environment(ButtonMapper.self) private var mapper

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Buttons")
                .font(.subheadline)
                .fontWeight(.medium)

            if !mapper.accessibilityGranted {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Accessibility permission needed to remap buttons")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Grant Accessibility…") {
                        mapper.requestAccessibility()
                    }
                    .controlSize(.small)
                }
            } else {
                // Slice 1 diagnostic: press a side button, see its number.
                HStack {
                    Text("Last side button:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(mapper.lastButtonNumber.map { "#\($0)" } ?? "—")
                        .font(.caption)
                        .monospacedDigit()
                        .fontWeight(.semibold)
                }
                Text(mapper.isRunning ? "Listening for button presses…" : "Tap not running")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}
