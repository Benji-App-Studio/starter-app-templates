import SwiftUI

/// CURRENCY: every currency by name with its code, searchable, the chosen one checked.
struct CurrencyList: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var shown: [String] {
        guard !query.isEmpty else { return Money.currencies }
        return Money.currencies.filter { $0.localizedStandardContains(query) || Money.name($0).localizedStandardContains(query) }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                SearchField(prompt: "Search", text: $query)
                    .padding(.bottom, Theme.Spacing.sm)
                ForEach(shown, id: \.self) { code in
                    Button {
                        model.currency = code
                        dismiss()
                    } label: {
                        VStack(spacing: 0) {
                            HStack(spacing: Theme.Spacing.sm) {
                                Text(Money.symbol(code))
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .frame(width: 44, alignment: .leading)
                                Text(Money.name(code))
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(1)
                                Spacer()
                                Text(code)
                                    .font(Theme.Typeface.footnote.monospaced())
                                    .foregroundStyle(Theme.secondary)
                                if code == model.currency {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Theme.accent)
                                }
                            }
                            .frame(minHeight: Theme.Size.row)
                            .contentShape(.rect)
                            HairlineRule()
                        }
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(code == model.currency ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .scrollDismissesKeyboard(.immediately)
        .toolbar {
            ToolbarItem(placement: .principal) { NavTitle("Currency") }
        }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
    }
}
