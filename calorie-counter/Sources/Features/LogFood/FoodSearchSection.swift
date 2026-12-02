import SwiftUI

/// Search the built-in list, or switch to typing it by hand (or scanning, once a scanner is plugged in).
struct FoodSearchSection: View {
    @Binding var query: String
    var focus: FocusState<LogField?>.Binding
    let onPick: (Food) -> Void
    let onManual: () -> Void
    let onScan: (() -> Void)?

    static let resultLimit = 8

    var body: some View {
        let results = FoodCatalog.search(query, limit: Self.resultLimit)
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            FoodSearchField(query: $query, focus: focus)
            HStack(spacing: Theme.Spacing.sm) {
                OutlineButton(title: "Enter by hand", systemImage: "pencil", action: onManual)
                if let onScan, let scanner = FoodScanning.scanner {
                    OutlineButton(title: scanner.label, systemImage: "camera", action: onScan)
                }
            }
            if results.isEmpty {
                Text("Nothing in the list matches. Enter it by hand instead.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .padding(.vertical, Theme.Spacing.sm)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(results) { food in
                        FoodResultRow(food: food) { onPick(food) }
                    }
                }
            }
        }
    }
}
