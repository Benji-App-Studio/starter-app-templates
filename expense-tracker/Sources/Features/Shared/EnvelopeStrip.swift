import SwiftUI

/// The envelopes side by side in the entry editor. The chosen one already shows what will be left.
struct EnvelopeStrip: View {
    let envelopes: [Envelope]
    @Binding var selection: Category?
    let amount: Double
    /// What the entry took before it was opened, so an edit does not count twice.
    var alreadySpent: (category: UUID, amount: Double)?

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { scroller in
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    ForEach(envelopes) { envelope in
                        Button { selection = envelope.category } label: { item(envelope) }
                            .buttonStyle(PressStyle())
                            .id(envelope.id)
                            .accessibilityLabel(envelope.category.name)
                            .accessibilityValue(line(envelope))
                            .accessibilityAddTraits(selection?.id == envelope.id ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xxs)
            }
            .scrollIndicators(.hidden)
            .padding(.horizontal, -Theme.Spacing.gutter)
            .onAppear { if let selection { scroller.scrollTo(selection.id, anchor: .center) } }
            .onChange(of: selection?.id) { _, id in
                withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { scroller.scrollTo(id, anchor: .center) }
            }
        }
        .sensoryFeedback(.selection, trigger: selection?.id) { _, _ in model.haptics }
    }

    private func item(_ envelope: Envelope) -> some View {
        let isOn = selection?.id == envelope.id
        let left = left(envelope)
        return VStack(spacing: 2) {
            EnvelopeView(tint: Theme.color(envelope.category.colorIndex), level: level(envelope, left: left), flap: left < 0.005 ? -1 : 1)
                .frame(width: 84)
                .animation(Motion.unlessReduced(Motion.notes, reduceMotion), value: left)
                .padding(.bottom, 2)
            Text(envelope.category.name)
                .font(Theme.Typeface.footnote.weight(isOn ? .semibold : .regular))
                .foregroundStyle(Theme.ink)
            Text(line(envelope))
                .font(Theme.Typeface.footnote.monospacedDigit())
                .foregroundStyle(left < -0.004 ? Theme.over : Theme.secondary)
                .contentTransition(reduceMotion ? .opacity : .numericText(value: left))
                .animation(Motion.unlessReduced(Motion.quick, reduceMotion), value: left)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: 92)
        .padding(.horizontal, 6)
        .padding(.vertical, Theme.Spacing.xs)
        .background(isOn ? Theme.accentWash : .clear, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .animation(Motion.quick, value: isOn)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .contentShape(.rect)
    }

    private func left(_ envelope: Envelope) -> Double {
        var left = envelope.left
        if let alreadySpent, alreadySpent.category == envelope.id { left += alreadySpent.amount }
        return selection?.id == envelope.id ? left - amount : left
    }

    private func level(_ envelope: Envelope, left: Double) -> Double {
        left < 0.005 ? 0 : max(min(left / max(envelope.filled, envelope.limit, 1), 1), 0.1)
    }

    private func line(_ envelope: Envelope) -> String {
        let left = left(envelope)
        return "\(model.money(abs(left))) \(left < -0.004 ? "over" : "left")"
    }
}
