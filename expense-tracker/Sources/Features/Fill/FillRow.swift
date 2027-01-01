import SwiftUI

/// One envelope of the fill page: a small picture, its name, and the amount between − and +. The
/// amount can also be typed.
struct FillRow: View {
    @Binding var draft: FillDraft
    let level: Double
    let symbol: String
    let canAdd: Bool
    let change: (Int) -> Void
    var remove: (() -> Void)?

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var text = ""
    @FocusState private var typing: Bool

    var body: some View {
        let layout = typeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        layout {
            HStack(spacing: Theme.Spacing.sm) {
                EnvelopeView(tint: Theme.color(draft.colorIndex), level: level)
                    .frame(width: 52)
                    .anchorPreference(key: FillAnchors.self, value: .bounds) { [draft.id: $0] }
                Text(draft.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    // One long word gets smaller, it does not break in two.
                    .lineLimit(draft.name.contains(" ") ? 2 : 1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 0) {
                stepper("minus", "Less for \(draft.name)", isEnabled: draft.amount > 0) { change(-1) }
                HStack(spacing: 1) {
                    Text(symbol).foregroundStyle(Theme.secondary)
                    TextField("Budget for \(draft.name)", text: $text, prompt: Text("0"))
                        .keyboardType(model.decimals ? .decimalPad : .numberPad)
                        .focused($typing)
                        .accessibilityLabel("Budget for \(draft.name)")
                        .fixedSize()
                }
                .font(Theme.Typeface.amount)
                .foregroundStyle(Theme.ink)
                .frame(minWidth: 58, minHeight: Theme.Size.hit)
                .contentShape(.rect)
                .onTapGesture { typing = true }
                stepper("plus", "More for \(draft.name)", isEnabled: canAdd) { change(1) }
            }
            .background(Theme.fill, in: .capsule)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .contextMenu {
            if let remove { Button("Take this envelope away", systemImage: "xmark", role: .destructive, action: remove) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityActions {
            if let remove { Button("Take this envelope away", action: remove) }
        }
        .onAppear { text = Money.editable(draft.amount, decimals: true) }
        .onChange(of: draft.amount) { _, new in
            if !typing { text = Money.editable(new, decimals: true) }
        }
        .onChange(of: text) { _, new in
            guard typing else { return }
            let clean = Money.cleanInput(new, decimals: model.decimals)
            if clean != new { text = clean }
            draft.amount = Money.parse(clean) ?? 0
        }
        .onChange(of: typing) { _, now in
            if !now { text = Money.editable(draft.amount, decimals: true) }
        }
    }

    private func stepper(_ symbol: String, _ label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(isEnabled ? Theme.ink : Theme.muted.opacity(0.5))
                .frame(width: 40, height: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle(depth: 0.88))
        .buttonRepeatBehavior(.enabled)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}
