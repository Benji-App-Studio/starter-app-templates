import SwiftUI

/// One award: how to earn it, when it was earned, and every time since.
struct AwardDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let status: AwardStatus

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    AwardBadge(status: status, size: 120)
                        .padding(.top, Theme.Spacing.md)
                    Text(status.award.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(status.award.detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    if let earned = status.earnedOn {
                        Label("Earned \(earned.formatted(date: .long, time: .omitted))", systemImage: "checkmark.seal.fill")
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
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Earned \(status.history.count) times")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            ForEach(status.history.prefix(12), id: \.self) { day in
                                Text(day.formatted(date: .abbreviated, time: .omitted))
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                            }
                        }
                        .card()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
