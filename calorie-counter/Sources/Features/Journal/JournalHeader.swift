import SwiftUI

/// The tinted top of the Journal: the streak pill and the "< Today >" day switcher.
struct JournalHeader: View {
    @Binding var day: Int
    let streak: Int

    var body: some View {
        HStack {
            Label("\(streak)", systemImage: "flame.fill")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: 36)
                .background(Theme.surface, in: .capsule)
                .accessibilityLabel("\(streak) day streak")
            Spacer()
            HStack(spacing: Theme.Spacing.xxs) {
                IconButton(title: "Previous day", systemImage: "chevron.left") { day = DayKey.shift(day, by: -1) }
                Text(DayKey.title(for: day))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(minWidth: 96)
                    .contentTransition(.numericText())
                IconButton(title: "Next day", systemImage: "chevron.right") { day = DayKey.shift(day, by: 1) }
                    .disabled(day >= DayKey.today)
                    .opacity(day >= DayKey.today ? 0.3 : 1)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .frame(minHeight: Theme.Size.target)
            Spacer()
            Color.clear.frame(width: 56, height: 1)
        }
        .animation(Motion.quick, value: day)
    }
}
