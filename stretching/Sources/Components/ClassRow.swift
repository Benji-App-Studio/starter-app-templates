import SwiftUI

/// A class in a list: its picture, title and subtitle, length and difficulty, then the heart.
struct ClassRow: View {
    let item: StretchClass
    var showsSchedule = false
    /// The part of the page the row is in, because one class can be on a page twice.
    var source = "row"
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side, or stacked at the accessibility text sizes so words never break.
    private func layout(_ spacing: CGFloat) -> AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: spacing))
    }

    private var zoomID: String { "\(source)-\(item.id)" }

    var body: some View {
        let row = layout(Theme.Spacing.sm)
        let meta = layout(Theme.Spacing.xs)
        row {
            NavigationLink(value: ClassRoute(classID: item.id, source: zoomID)) {
                HStack(spacing: Theme.Spacing.sm) {
                    PoseArt(art: item.art, radius: 0, padding: Theme.Spacing.xxs)
                        .frame(width: Theme.Size.classThumb.width, height: Theme.Size.classThumb.height)
                        .overlay(alignment: .bottom) { ThreadLine(category: item.category) }
                        .clipShape(.rect(cornerRadius: Theme.Radius.control))
                        .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(item), compact: true) }
                        .zoomSource(zoomID)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(item.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                        Text(item.subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        meta {
                            Text("\(item.minutes(at: model.level)) min")
                                .font(Theme.Typeface.caption.weight(.medium))
                                .foregroundStyle(Theme.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            Bolts(level: item.difficulty)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            HStack(spacing: Theme.Spacing.sm) {
                FavoriteButton(classID: item.id)
                if showsSchedule {
                    ScheduleButton(item: item)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}
