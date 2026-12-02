import SwiftUI

/// One drawn object, one sentence and at most one action, leading-aligned like the rest of the screen.
struct EmptyState: View {
    let mark: EmptyMark.Kind
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            EmptyMark(kind: mark)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let actionTitle, let action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
