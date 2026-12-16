import SwiftUI

/// One award: how to earn it, when it was earned, and every time since.
struct AwardDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let status: AwardStatus
    @State private var shown = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    AwardBadge(status: status, size: Theme.Size.badgeLarge)
                        .scaleEffect(shown || reduceMotion || !status.isEarned ? 1 : 0.9)
                        .opacity(shown || !status.isEarned ? 1 : 0)
                        .padding(.top, Theme.Spacing.md)
                    if status.history.count > 1 {
                        Text("\(status.history.count)×")
                            .font(Theme.Typeface.headline)
                            .monospacedDigit()
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(status.award.tier.color, in: .capsule)
                            .accessibilityLabel("Earned \(status.history.count) times")
                    }
                    Text(status.award.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(status.award.detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    if let earned = status.earnedOn {
                        Label("\(status.history.count > 1 ? "First earned" : "Earned") \(earned.formatted(date: .long, time: .omitted))",
                              systemImage: "checkmark.seal.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.mint)
                    } else {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text("\(Int(status.progress * 100))% of the way")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Meter(value: status.progress, tint: status.award.tier.color)
                        }
                        .card()
                    }
                    if status.history.count > 1 {
                        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                            Text("History")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            ForEach(months, id: \.month) { group in
                                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                    HStack {
                                        Text(group.month.formatted(.dateTime.month(.wide).year()))
                                        Spacer()
                                        Text(group.days.count == 1 ? "1 time" : "\(group.days.count) times")
                                    }
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                                    VStack(spacing: 0) {
                                        ForEach(group.days, id: \.self) { day in
                                            HStack(spacing: Theme.Spacing.sm) {
                                                Image(systemName: "checkmark.seal.fill")
                                                    .foregroundStyle(status.award.tier.color)
                                                    .accessibilityHidden(true)
                                                Text(day.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                                                    .font(Theme.Typeface.body)
                                                    .foregroundStyle(Theme.ink)
                                                Spacer()
                                            }
                                            .frame(minHeight: Theme.Size.tap)
                                            if day != group.days.last {
                                                Divider().overlay(Theme.hairline)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, Theme.Spacing.md)
                                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, Theme.Spacing.sm)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .onAppear {
                withAnimation(Motion.gated(Motion.step, reduceMotion: reduceMotion)) { shown = true }
            }
            .sensoryFeedback(.success, trigger: shown) { _, new in new && status.isEarned }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// The last twelve times, newest first, grouped by month.
    private var months: [(month: Date, days: [Date])] {
        let calendar = Calendar.current
        let recent = Array(status.history.sorted(by: >).prefix(12))
        let grouped = Dictionary(grouping: recent) { calendar.dateInterval(of: .month, for: $0)?.start ?? $0 }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }
}
