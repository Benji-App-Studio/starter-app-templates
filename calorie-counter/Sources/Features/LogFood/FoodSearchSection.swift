import SwiftUI

/// Search the built-in list, or switch to typing it by hand (or scanning, once a scanner is plugged in).
/// Whatever was typed in the search goes with you to the by-hand form as the food's name.
struct FoodSearchSection: View {
    @Binding var query: String
    var focus: FocusState<LogField?>.Binding
    let onPick: (Food) -> Void
    let onManual: () -> Void
    let onScan: (() -> Void)?

    static let resultLimit = 8

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        let results = FoodCatalog.search(query, limit: Self.resultLimit)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            FoodSearchField(query: $query, focus: focus) { submit(results) }
            HStack(spacing: Theme.Spacing.sm) {
                OutlineButton(title: "Enter by hand", systemImage: "pencil", action: onManual)
                if let onScan, let scanner = FoodScanning.scanner {
                    OutlineButton(title: scanner.label, systemImage: "camera", action: onScan)
                }
            }
            if results.isEmpty {
                NoFoodMatch(query: trimmedQuery, onManual: onManual)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    if trimmedQuery.isEmpty {
                        Text("Type to search \(FoodCatalog.foods.count) foods, or pick one below")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .padding(.bottom, Theme.Spacing.xxs)
                    }
                    LazyVStack(spacing: 0) {
                        ForEach(results) { food in
                            FoodResultRow(food: food) { onPick(food) }
                        }
                    }
                }
            }
        }
    }

    /// Return on the search keyboard: one match is picked, no match goes to the by-hand form with the
    /// name filled in, several matches just put the keyboard away so the list shows.
    private func submit(_ results: [Food]) {
        guard !trimmedQuery.isEmpty else { return }
        if results.count == 1, let only = results.first {
            onPick(only)
        } else if results.isEmpty {
            onManual()
        } else {
            focus.wrappedValue = nil
        }
    }
}
