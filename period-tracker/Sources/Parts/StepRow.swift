import SwiftUI

/// A number that is changed with two buttons.
struct StepRow: View {
    let title: String
    let value: Int
    let limits: ClosedRange<Int>
    /// "28 days"
    let text: (Int) -> String
    let onChange: (Int) -> Void

    var body: some View {
        FormRow(title: title) {
            HStack(spacing: Theme.Spacing.xxs) {
                button("minus", -1)
                Text(text(value)).font(Theme.Typeface.strong).monospacedDigit().contentTransition(.numericText(value: Double(value)))
                    .lineLimit(1).fixedSize().frame(minWidth: 72)
                button("plus", 1)
            }
            .padding(.leading, 12)
            .animation(Motion.quick, value: value)
        }
        .foregroundStyle(Theme.ink)
        .sensoryFeedback(.selection, trigger: value)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(text(value))
        .accessibilityAdjustableAction { change($0 == .increment ? 1 : -1) }
    }

    private func button(_ symbol: String, _ step: Int) -> some View {
        Button { change(step) } label: {
            Image(systemName: symbol).font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.ink)
                .frame(width: 36, height: 36).background(Theme.well, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit).contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .disabled(!limits.contains(value + step))
        .opacity(limits.contains(value + step) ? 1 : 0.35)
    }

    private func change(_ step: Int) {
        let new = value + step
        if limits.contains(new) { onChange(new) }
    }
}
