import SwiftData
import SwiftUI

/// Insights: today's date over the week's nights, the quality dial from your ratings, minutes
/// listened against your goal, and last night waiting for a rating.
struct InsightsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \NightSession.startedAt, order: .reverse) private var sessions: [NightSession]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Counts saved ratings, so the success tap plays once per night rated.
    @State private var ratedCount = 0

    private var bars: [NightBar] { NightCalendar.lastSevenNights(sessions) }

    /// Rested 100, okay 60, rough 25, averaged over the week's rated nights.
    private var score: Int? {
        let weekStart = bars.first?.night ?? .distantPast
        let ratings = sessions.filter { $0.startedAt >= weekStart }.compactMap(\.rating)
        guard !ratings.isEmpty else { return nil }
        let total = ratings.reduce(0) { sum, rating in
            sum + (rating == .rested ? 100 : rating == .okay ? 60 : 25)
        }
        return total / ratings.count
    }

    private var weekMinutes: Int { bars.reduce(0) { $0 + $1.minutes } }
    private var unrated: NightSession? { sessions.first { $0.rating == nil } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Insights")
                        .font(Theme.Typeface.greeting)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                dayStrip

                InsightCard(title: "Sleep quality") {
                    VStack(spacing: Theme.Spacing.xs) {
                        QualityGauge(score: score)
                        Text(score == nil ? "No sleep quality yet" : "From the nights you rated this week")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(score == nil ? "Play a mix tonight, then tell us how you slept." : "Rate each morning to keep it current.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }

                if let night = unrated {
                    InsightCard(title: NightFormat.night(night.startedAt)) {
                        Text("\(SoundLibrary.list(night.sounds)) for \(NightFormat.duration(night.duration)).")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        RatingPicker { rating in
                            withAnimation(Motion.animation(Motion.step, reduceMotion: reduceMotion)) {
                                night.rating = rating
                                try? context.save()
                            }
                            ratedCount += 1
                        }
                    }
                    .transition(.opacity)
                }

                InsightCard(title: "This week") {
                    HStack(alignment: .firstTextBaseline) {
                        Text(weekMinutes == 0 ? "0 min" : NightFormat.duration(Double(weekMinutes) * 60))
                            .font(Theme.Typeface.statValue.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                        Text("of sound")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Spacer()
                        Button("Goal \(NightFormat.goal(model.goalMinutes))") { model.presentsProfile = true }
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .buttonStyle(PressStyle())
                    }
                    WeekBars(bars: bars, goalMinutes: model.goalMinutes)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background { AppBackdrop() }
        .sensoryFeedback(.success, trigger: ratedCount)
    }

    /// Seven fixed circles across the width, so the dates stop growing at xxxLarge; each day reads
    /// in full to VoiceOver.
    private var dayStrip: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(bars) { bar in
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(bar.night, format: .dateTime.weekday(.narrow))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Text(bar.night, format: .dateTime.day())
                        .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                        .foregroundStyle(bar.isTonight || bar.minutes > 0 ? Theme.ink : Theme.muted)
                        .frame(width: 38, height: 38)
                        .background(bar.minutes > 0 && !bar.isTonight ? Theme.accent.opacity(0.18) : .clear, in: .circle)
                        // Tonight is ringed, the way a calendar marks today.
                        .overlay {
                            if bar.isTonight {
                                Circle().strokeBorder(Theme.ink, lineWidth: 2)
                            }
                        }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(bar.night.formatted(.dateTime.weekday(.wide).day()))
                .accessibilityValue(bar.minutes > 0 ? "Listened" : "No sound")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
