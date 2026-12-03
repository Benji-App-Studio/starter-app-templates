import SwiftUI

/// "‹ AUGUST 2026 ›": steps through budget periods. Tapping the title returns to the current one.
struct PeriodNavigator: View {
    let title: String
    let isCurrent: Bool
    let step: (Int) -> Void
    let reset: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button("Previous period", systemImage: "chevron.left") { step(-1) }
                .labelStyle(.iconOnly)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
            Button(action: reset) {
                HStack(spacing: Theme.Spacing.xxs) {
                    NavTitle(title)
                        .contentTransition(.numericText())
                    if !isCurrent {
                        Circle()
                            .fill(Theme.accent)
                            .frame(width: 6, height: 6)
                            .accessibilityHidden(true)
                    }
                }
                .frame(minHeight: Theme.Size.hit)
            }
            .accessibilityHint(isCurrent ? "" : "Returns to the current period")
            Button("Next period", systemImage: "chevron.right") { step(1) }
                .labelStyle(.iconOnly)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
        }
        .buttonStyle(PressStyle())
        .foregroundStyle(Theme.ink)
        .font(Theme.Typeface.nav)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
