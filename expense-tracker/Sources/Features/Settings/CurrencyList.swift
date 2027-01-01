import SwiftUI

/// Every currency by its name, with a search field. The chosen one has a check.
struct CurrencyList: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var shown: [String] {
        guard !query.isEmpty else { return Money.currencies }
        return Money.currencies.filter { $0.localizedStandardContains(query) || Money.name($0).localizedStandardContains(query) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                SearchField(prompt: "Search", text: $query)
                if shown.isEmpty {
                    Text("There is no currency with “\(query)” in its name.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .card()
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(shown, id: \.self) { code in
                            Button {
                                selection = code
                                dismiss()
                            } label: {
                                HStack(spacing: Theme.Spacing.sm) {
                                    Text(Money.name(code))
                                        .font(Theme.Typeface.body)
                                        .foregroundStyle(Theme.ink)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: Theme.Spacing.xs)
                                    Text(code)
                                        .font(Theme.Typeface.footnote.monospaced())
                                        .foregroundStyle(Theme.secondary)
                                    Image(systemName: "checkmark")
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(Theme.accentInk)
                                        .opacity(code == selection ? 1 : 0)
                                }
                                .padding(.vertical, Theme.Spacing.xs)
                                .frame(minHeight: Theme.Size.row)
                                .contentShape(.rect)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(Money.name(code))
                            .accessibilityAddTraits(code == selection ? [.isButton, .isSelected] : .isButton)
                            if code != shown.last { RowRule() }
                        }
                    }
                    .rowsCard()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .toolbar { ToolbarItem(placement: .principal) { BarTitle("Currency") } }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
    }
}
