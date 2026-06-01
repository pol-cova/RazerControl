import SwiftUI

struct ButtonsView: View {
    @Environment(ButtonMapper.self) private var mapper

    var body: some View {
        @Bindable var m = mapper
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Buttons", systemImage: "cursorarrow.click")

            if !mapper.accessibilityGranted {
                permissionPrompt
            } else {
                buttonRow("Forward", subtitle: "Side button #4", selection: $m.forwardAction)
                buttonRow("Back", subtitle: "Side button #3", selection: $m.backAction)
            }
        }
        .padding(.horizontal, UI.hPad)
        .padding(.vertical, UI.vPad)
    }

    private var permissionPrompt: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Accessibility permission is required to remap buttons.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Grant Accessibility…") {
                mapper.requestAccessibility()
            }
            .controlSize(.small)
        }
    }

    private func buttonRow(
        _ title: String,
        subtitle: String,
        selection: Binding<MouseAction>
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.callout)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Picker("", selection: selection) {
                ForEach(MouseAction.allCases) { action in
                    Text(action.label).tag(action)
                }
            }
            .labelsHidden()
            .frame(width: 140)
        }
    }
}
