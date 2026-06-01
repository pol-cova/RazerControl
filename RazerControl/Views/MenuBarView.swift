import SwiftUI

struct MenuBarView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Razer DeathAdder V2")
                .font(.headline)
            Text("Not connected")
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(width: 260)
    }
}
