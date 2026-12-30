import SwiftUI

/// Back (or Close) on the left, an optional title, an optional trailing button: the top of flows.
struct FlowHeader: View {
    var title: String?
    var leading: FlowHeaderButton = .back
    @Environment(\.flowLeading) private var flowLeading
    var trailingTitle: String?
    var trailingAction: (() -> Void)?
    let onLeading: () -> Void

    var body: some View {
        HStack {
            let button = leading == .close ? flowLeading : leading
            IconButton(title: button.title, systemImage: button.symbol, tint: Theme.ink, action: onLeading)
                .background(Theme.onSky, in: .circle)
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
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .gustStill()
    }
}
