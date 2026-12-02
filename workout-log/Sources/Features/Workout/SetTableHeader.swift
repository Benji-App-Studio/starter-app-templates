import SwiftUI

/// The column labels over a set table, on the same widths as the rows so columns line up.
struct SetTableHeader: View {
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text("Set").frame(width: Theme.Size.setColumn)
            Text(units.rawValue).frame(maxWidth: .infinity)
            Text("Reps").frame(maxWidth: .infinity)
            Text("Done").frame(width: Theme.Size.checkColumn)
        }
        .font(Theme.Typeface.column)
        .foregroundStyle(Theme.muted)
        .lineLimit(1)
        .minimumScaleFactor(Theme.Fit.label)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityHidden(true)
    }
}
