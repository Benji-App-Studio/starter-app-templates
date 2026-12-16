import SwiftUI

/// "More…" at the right of an editor section: a plain text link in the live tint, 44 points tall.
struct SectionLink: View {
    let title: String
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .foregroundStyle(.tint)
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
