import SwiftUI

/// A class in a horizontal row: Noa in its main pose, title, length and difficulty, with heart and +.
/// The line under the picture is the yarn the class adds to your mat.
struct ClassCard: View {
    let item: StretchClass
    /// The row the card is in, because one class can be in two rows of a page.
    let source: String
    var width: CGFloat = 212
    @Environment(AppModel.self) private var model

    private var zoomID: String { "\(source)-\(item.id)" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: ClassRoute(classID: item.id, source: zoomID)) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    PoseArt(art: item.art, radius: 0)
                        .frame(height: width * 0.68)
                        .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(item)) }
                        .overlay(alignment: .bottom) { ThreadLine(category: item.category) }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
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
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.xxs)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            HStack(spacing: 0) {
                FavoriteButton(classID: item.id)
                ScheduleButton(item: item)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.xxs)
        }
        .frame(width: width)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .zoomSource(zoomID)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
