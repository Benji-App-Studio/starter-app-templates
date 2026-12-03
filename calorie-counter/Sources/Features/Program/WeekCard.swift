import SwiftUI

/// One "End of week N" card in the program carousel.
struct WeekCard: View {
    let week: Int
    let art: String
    let text: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Art(art)
                .padding(Theme.Spacing.xs)
                .frame(width: 80, height: 80)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("End of week \(week)")
                    .font(Theme.Typeface.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.fat, in: .rect(cornerRadius: Theme.Radius.chip))
                Text(text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxHeight: .infinity)
        .background(Theme.peach, in: .rect(cornerRadius: Theme.Radius.panel))
    }
}
