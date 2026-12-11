import SwiftUI

/// A class in a list: art, title, length, points and difficulty, then the heart.
struct ClassRow: View {
    let item: StretchClass
    var showsSchedule = false
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            NavigationLink(value: item) {
                HStack(spacing: Theme.Spacing.sm) {
                    PoseArt(art: item.art, radius: Theme.Radius.control, padding: Theme.Spacing.xxs)
                        .frame(width: Theme.Size.classThumb, height: Theme.Size.classThumb)
                        .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(item), compact: true) }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(item.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: Theme.Spacing.xs) {
                            Text("\(item.minutes) min · \(item.category.title)")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                            Bolts(level: item.difficulty)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            FavoriteButton(classID: item.id)
            if showsSchedule {
                ScheduleButton(item: item)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}
