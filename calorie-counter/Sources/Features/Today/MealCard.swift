import SwiftUI

/// One meal of the day. The next one is big and has the way to log it; the others are one row until they
/// have food.
struct MealCard: View {
    let meal: Meal
    let logs: [FoodLog]
    let budget: Int
    let isNext: Bool
    let again: [Repeat]
    let onAdd: () -> Void
    let onAgain: () -> Void
    let onOpen: (FoodLog) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize

    private var eaten: Int { logs.reduce(0) { $0 + $1.calories } }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Art(meal.art, height: isNext ? 72 : 48)
                    .frame(width: isNext ? 92 : 56, height: isNext ? 72 : 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.label)
                        .font(isNext ? Theme.Typeface.title : Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(logs.isEmpty ? "about \(budget.formatted()) kcal" : "\(eaten.formatted()) of about \(budget.formatted()) kcal")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.body)
                }
                Spacer(minLength: 0)
                if !isNext {
                    RoundButton(title: "Add to \(meal.label.lowercased())", symbol: "plus", fill: Theme.inset, action: onAdd)
                }
            }
            if isNext { nextActions }
            if !logs.isEmpty {
                VStack(spacing: 0) {
                    ForEach(logs) { log in
                        LogRow(log: log) { onOpen(log) }
                            .transition(Motion.row(reduceMotion: reduceMotion))
                    }
                }
                .background(Theme.inset, in: .rect(cornerRadius: Theme.Radius.tile, style: .continuous))
                .clipShape(.rect(cornerRadius: Theme.Radius.tile, style: .continuous))
            }
        }
        .card()
    }

    private var nextActions: some View {
        TextFitStack {
            Button("Add food", action: onAdd)
                .buttonStyle(.strongChip)
            if let first = again.first {
                Button(action: onAgain) {
                    Label(again.count == 1 ? first.food.shortName : "\(first.food.shortName) + \(again.count - 1)", systemImage: "arrow.counterclockwise")
                        .lineLimit(textSize.isAccessibilitySize ? 2 : 1)
                }
                .buttonStyle(.chip)
                .accessibilityLabel("Log again: \(again.map(\.food.name).joined(separator: ", "))")
            }
            if !textSize.isAccessibilitySize { Spacer(minLength: 0) }
        }
    }
}

/// One logged food inside a meal.
private struct LogRow: View {
    let log: FoodLog
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                TextFitStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(log.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text(log.amountText).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(log.calories, format: .number)
                        .font(Theme.Typeface.strong.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.press)
        .accessibilityLabel("\(log.name), \(log.amountText), \(log.calories) calories")
    }
}

extension FoodLog {
    /// "1 cup" or "1.5 × 1 cup".
    var amountText: String {
        let serving = food.serving
        return servings == 1 ? serving : "\(Units.number(servings)) × \(serving)"
    }
}

private extension Meal {
    var art: String {
        switch self {
        case .breakfast: "meal-breakfast"
        case .lunch: "meal-lunch"
        case .dinner: "meal-dinner"
        case .snack: "meal-snack"
        }
    }
}
