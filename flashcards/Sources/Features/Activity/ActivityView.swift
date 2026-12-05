import SwiftData
import SwiftUI

struct ActivityView: View {
    @Environment(AppModel.self) private var model
    @Query private var reviews: [ReviewLog]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var showsGoal = false

    private var streak: Streak { Streak(dates: reviews.map(\.date)) }
    private var todayCount: Int { reviews.filter { Calendar.current.isDateInToday($0.date) }.count }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.sm) {
                    tile(art: "art-flame", value: streak.current(), label: "Day streak")
                    tile(art: "art-trophy", value: streak.longest, label: "Longest streak")
                }
                goalCard
                MonthCalendar(month: $month, streak: streak)
                    .padding(Theme.Spacing.md)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background)
        .navigationTitle("Activity")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsGoal) { DailyGoalSheet() }
    }

    private func tile(art: String, value: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)
            Text("\(value)")
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private var goalCard: some View {
        let progress = min(1, Double(todayCount) / Double(max(model.dailyGoal, 1)))
        return HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().stroke(Theme.raised, lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.success, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(Motion.fill, value: progress)
                Text("\(todayCount)")
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
            .frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 2) {
                Text("Daily goal").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(todayCount >= model.dailyGoal ? "Done for today. Nice."
                                                   : "Study \(model.dailyGoal) cards a day")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer()
            Button { showsGoal = true } label: {
                Text("Edit")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
