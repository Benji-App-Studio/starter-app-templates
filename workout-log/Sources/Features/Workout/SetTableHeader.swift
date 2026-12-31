import SwiftUI

/// The column labels over a set table, on the same widths as the rows so columns line up.
struct SetTableHeader: View {
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text("Set").frame(width: Theme.Size.setColumn)
            Text("Prev").frame(width: Theme.Size.previousColumn)
            Text(units.rawValue).frame(maxWidth: .infinity)
            Text("Reps").frame(maxWidth: Theme.Size.repsField)
            Image(systemName: "checkmark").frame(width: Theme.Size.checkColumn)
        }
        .textCase(.uppercase)
        .font(Theme.Typeface.column)
        .foregroundStyle(Theme.muted)
        .lineLimit(1)
        .minimumScaleFactor(Theme.Fit.label)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityHidden(true)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
