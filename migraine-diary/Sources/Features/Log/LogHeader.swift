import SwiftUI

/// Close, the step title with "n/N", a menu, and one short bar per step under them.
struct LogHeader<MenuContent: View>: View {
    let title: String
    let position: Int
    let total: Int
    let onClose: () -> Void
    @ViewBuilder let menu: MenuContent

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
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(1...max(total, 1), id: \.self) { index in
                    Capsule()
                        .fill(index <= position ? Theme.accent : Theme.track)
                        .frame(height: Theme.Size.progressBar)
                }
            }
            .motion(Motion.value, value: position)
            .padding(.horizontal, Theme.Spacing.gutter)
            .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
