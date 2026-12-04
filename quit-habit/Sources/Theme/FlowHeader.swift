import SwiftUI

/// Back (or Close) on the left, an optional title, an optional trailing button: the top of flows.
struct FlowHeader: View {
    var title: String?
    var leading: FlowHeaderButton = .back
    var trailingTitle: String?
    var trailingAction: (() -> Void)?
    let onLeading: () -> Void

    var body: some View {
        HStack {
            Button(action: onLeading) {
                Text(leading.title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accentInk)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            Spacer(minLength: Theme.Spacing.sm)
            if let title {
                Text(title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.sm)
            }
            if let trailingTitle, let trailingAction {
                Button(trailingTitle, action: trailingAction)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accentInk)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget, alignment: .trailing)
                    .buttonStyle(PressStyle())
            } else {
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
