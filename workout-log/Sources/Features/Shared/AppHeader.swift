import SwiftData
import SwiftUI

/// The bar on top of the Workout, Home, Ranks and Nutrition tabs: avatar, level and XP bar, streak,
/// coins and the reminders bell. Everything is computed from finished workouts and `AppModel`.
struct AppHeader: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var workouts: [Workout]
    let onBell: () -> Void

    var body: some View {
        let xp = ProgressMath.totalXP(workouts, bonus: model.bonusXP)
        let level = ProgressMath.level(forXP: xp)
        HStack(spacing: Theme.Spacing.sm) {
            Image(model.profile.avatarAsset)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.headerAvatar, height: Theme.Size.headerAvatar, alignment: .top)
                .background(Theme.raised)
                .clipShape(.circle)
                .overlay {
                    Circle().strokeBorder(model.proBorder && model.entitled ? Theme.gold : Theme.hairline,
                                          lineWidth: Theme.Size.selectBorder)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Lv.\(level)")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                FillBar(value: ProgressMath.levelProgress(forXP: xp), tint: Theme.select, height: Theme.Size.xpBar)
                    .frame(maxWidth: Theme.Size.chip * 1.5)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Level \(level)")
            Spacer(minLength: Theme.Spacing.xs)
            stat(image: "flame", value: ProgressMath.streakDays(workouts), label: "day streak")
            stat(image: "coin", value: model.coins, label: "coins")
            Button(action: onBell) {
                Image(systemName: "bell.fill")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Reminders")
        }
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private func stat(image: String, value: Int, label: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.headerIcon, height: Theme.Size.headerIcon)
            Text(value, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }
}
