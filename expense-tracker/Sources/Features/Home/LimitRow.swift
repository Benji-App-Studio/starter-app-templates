import SwiftUI

/// A budgeted category in the Budget screen: its limit as a typed amount, and a remove button.
struct LimitRow: View {
    @Environment(AppModel.self) private var model
    let category: Category
    @State private var text = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex)
                Text(category.name)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Spacer(minLength: Theme.Spacing.xs)
                AmountField(label: "\(category.name) limit", text: $text, currency: model.currency)
                Button("Remove \(category.name)", systemImage: "xmark") {
                    withAnimation(Motion.quick) { category.limit = nil }
                }
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: 32, height: Theme.Size.hit)
            }
            .frame(minHeight: Theme.Size.row)
            DashedRule()
        }
        .onAppear { text = Money.editable(category.limit, decimals: true) }
        .onChange(of: text) { _, new in
            if category.limit != nil { category.limit = Money.parse(new) ?? 0 }
        }
    }
}
