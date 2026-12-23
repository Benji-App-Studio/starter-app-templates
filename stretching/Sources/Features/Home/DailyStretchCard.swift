import SwiftUI

/// Today's free class, the same for everyone on a given day.
struct DailyStretchCard: View {
    let item: StretchClass
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Daily stretch")
            NavigationLink(value: item) {
                HStack(spacing: Theme.Spacing.md) {
                    PoseArt(art: item.art, radius: Theme.Radius.control, padding: Theme.Spacing.xs)
                        .frame(width: 96, height: 96)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(item.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(item.subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        HStack(spacing: Theme.Spacing.xs) {
                            Text("\(item.minutes(at: model.level)) min · \(item.minutes(at: model.level)) points")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.secondary)
                            Bolts(level: item.difficulty)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .card(padding: Theme.Spacing.sm)
            }
            .buttonStyle(PressStyle())
        }
    }
}
