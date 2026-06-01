import SwiftUI

/// Consistent section header used across the popover sections.
struct SectionHeader: View {
    let title: String
    let systemImage: String
    var trailing: AnyView? = nil

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 14)
            Text(title.uppercased())
                .font(.caption2)
                .fontWeight(.semibold)
                .tracking(0.5)
                .foregroundStyle(.secondary)
            Spacer()
            if let trailing { trailing }
        }
    }
}

/// Shared layout constants so every section lines up.
enum UI {
    static let hPad: CGFloat = 14
    static let vPad: CGFloat = 12
    static let popoverWidth: CGFloat = 300
    static let corner: CGFloat = 8
}
