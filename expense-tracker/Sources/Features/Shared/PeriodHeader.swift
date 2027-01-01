import SwiftUI

/// The top of a tab that looks at one period: its name, the two arrows, and the tab's own buttons.
struct PeriodHeader<Trailing: View>: View {
    @Binding var offset: Int
    @ViewBuilder var trailing: Trailing
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button { step(-offset) } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(model.period(offset: offset).title(now: model.today))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.opacity)
                    if offset != 0 {
                        Text("Back to now")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.accentInk)
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit + 12, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .allowsHitTesting(offset != 0)
            .accessibilityRemoveTraits(offset == 0 ? .isButton : [])
            .accessibilityAddTraits(.isHeader)
            .accessibilityHint(offset == 0 ? "" : "Goes back to the open period")
            HStack(spacing: 0) {
                arrow("chevron.left", "Period before") { step(-1) }
                arrow("chevron.right", "Next period") { step(1) }
            }
            .background(Theme.card, in: .capsule)
            trailing
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.top, Theme.Spacing.xs)
        .sensoryFeedback(.selection, trigger: offset) { _, _ in model.haptics }
    }

    private func arrow(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func step(_ count: Int) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { offset += count }
    }
}
