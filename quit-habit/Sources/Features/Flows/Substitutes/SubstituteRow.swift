import SwiftUI

struct SubstituteRow: View {
    let substitute: Substitute
    let currencyCode: String
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            substitute.kindValue.art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(substitute.name).font(Theme.Typeface.labelStrong).foregroundStyle(Theme.ink)
                Text("\(substitute.strength) · \(substitute.perDay) a day · \(Currency.format(substitute.costPerDay, code: currencyCode, fractions: true)) a day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            IconButton(title: "Remove \(substitute.name)", systemImage: "trash", tint: Theme.danger, action: onDelete)
        }
        .card(padding: Theme.Spacing.sm)
    }
}
