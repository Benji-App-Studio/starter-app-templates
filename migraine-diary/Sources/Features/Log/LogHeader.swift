import SwiftUI

/// Close, the step title with "n/N", a menu, and the progress bar under them.
struct LogHeader<MenuContent: View>: View {
    let title: String
    let position: Int
    let total: Int
    let onClose: () -> Void
    @ViewBuilder let menu: MenuContent

    private var fraction: CGFloat { CGFloat(position) / CGFloat(max(total, 1)) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xs) {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Close")
                Spacer(minLength: 0)
                VStack(spacing: 0) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("\(position)/\(total)")
                        .font(Theme.Typeface.small.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                Menu {
                    menu
                } label: {
                    Image(systemName: "ellipsis")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .accessibilityLabel("More")
            }
            Capsule()
                .fill(Theme.track)
                .frame(height: Theme.Size.progressBar)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule().fill(Theme.accent).frame(width: proxy.size.width * fraction)
                    }
                }
                .motion(Motion.value, value: fraction)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
