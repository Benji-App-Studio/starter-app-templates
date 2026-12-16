import SwiftUI

/// A class in a horizontal row: art, title, length and difficulty, with heart and + below.
struct ClassCard: View {
    let item: StretchClass
    var width: CGFloat = 200
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            NavigationLink(value: item) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    PoseArt(art: item.art, radius: Theme.Radius.control)
                        .frame(height: width * 0.7)
                        .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(item)) }
                    Text(item.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2, reservesSpace: true)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("\(item.minutes(at: model.level)) min")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Bolts(level: item.difficulty)
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            HStack(spacing: 0) {
                FavoriteButton(classID: item.id)
                ScheduleButton(item: item)
                Spacer(minLength: 0)
            }
            .padding(.leading, -Theme.Spacing.sm)
        }
        .frame(width: width)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
