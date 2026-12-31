import SwiftUI

/// The streak: today's calendar leaf, the days in a row, and this week.
struct StreakPanel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let streak: Streak

    var body: some View {
        let days = streak.current()
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack(spacing: Theme.Spacing.lg) {
                if !typeSize.isAccessibilitySize { leaf }
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(days)")
                        .font(Theme.Typeface.number)
                        .contentTransition(.numericText(value: Double(days)))
                        .frame(height: 62)
                    Text(days == 1 ? "day in a row" : "days in a row")
                        .font(Theme.Typeface.title)
                    Text(streak.longest > days ? "Your best is \(streak.longest)" : days > 0 ? "This is your best" : "Study one card to start")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white)
            .accessibilityElement(children: .combine)
            WeekRow(streak: streak)
                .padding(.vertical, Theme.Spacing.sm)
                .padding(.horizontal, Theme.Spacing.xs)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.streak, in: .rect(cornerRadius: Theme.Radius.flashcard))
    }

    private var leaf: some View {
        let isStudied = streak.isActive(.now)
        return VStack(spacing: 0) {
            Text(Date.now, format: .dateTime.weekday(.abbreviated))
                .font(Theme.Typeface.cover(15))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 27)
                .background(Theme.flame)
            Text(Date.now, format: .dateTime.day())
                .font(.system(size: 54, weight: .black).width(.condensed))
                .foregroundStyle(Theme.onPaper)
                .frame(maxHeight: .infinity)
        }
        .frame(width: 92, height: 108)
        .background(Theme.paper)
        .clipShape(.rect(cornerRadius: Theme.Radius.box))
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.box).fill(Theme.paperEdge).offset(y: 5)
        }
        .overlay(alignment: .bottomTrailing) {
            if isStudied {
                Image("art-flame").resizable().scaledToFit().frame(width: 58, height: 58).offset(x: 16, y: 13)
            }
        }
        .accessibilityHidden(true)
    }
}
