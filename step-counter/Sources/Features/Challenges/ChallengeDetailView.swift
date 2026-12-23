import SwiftData
import SwiftUI

/// What a challenge asks, how it is going day by day, and join or leave.
struct ChallengeDetailView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @Query private var days: [DayActivity]
    @Query private var runs: [ChallengeRun]
    let challenge: Challenge
    @State private var confirmsLeave = false

    private var index: ActivityIndex { ActivityIndex(days: days) }
    private var run: ChallengeRun? {
        runs.filter { $0.challengeID == challenge.id }.max { $0.startDay < $1.startDay }
    }
    private var progress: ChallengeProgress? {
        run.map { ChallengeProgress(run: $0, challenge: challenge, index: index) }
    }
    private var isActive: Bool { progress?.state == .active }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: challenge.symbol)
                        .font(.system(size: Theme.Size.challengeGlyph, weight: .semibold))
                        .foregroundStyle(Theme.mint)
                        .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                        .background(Theme.mintSoft, in: Hexagon())
                    Text(challenge.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(challenge.detail)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, Theme.Spacing.md)

                if let progress {
                    status(progress)
                    dayGrid(progress)
                }

                if isActive {
                    Button(role: .destructive) { confirmsLeave = true } label: {
                        Text("Leave challenge")
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                } else {
                    PrimaryButton(title: progress == nil ? "Start today" : "Try again from today") { join() }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: run?.startDay)
        }
        .background(Theme.background)
        .navigationTitle(challenge.title)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: run?.startDay) { _, new in new != nil }
        .sensoryFeedback(.warning, trigger: confirmsLeave) { _, new in new }
        .confirmationDialog("Leave this challenge?", isPresented: $confirmsLeave, titleVisibility: .visible) {
            Button("Leave", role: .destructive) { leave() }
        } message: {
            Text("Your steps stay. Only the challenge stops.")
        }
    }

    private func status(_ progress: ChallengeProgress) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(progress.summary)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(progress.state == .active ? "\(progress.daysLeft) days left" : stateTitle(progress.state))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Meter(value: progress.fraction, tint: progress.state == .won ? Theme.Tier.gold : Theme.mint)
        }
        .card()
    }

    private func dayGrid(_ progress: ChallengeProgress) -> some View {
        let target: Int? = if case .everyDay(let steps) = challenge.rule { steps } else { nil }
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 7),
                         spacing: Theme.Spacing.xs) {
            ForEach(0..<challenge.days, id: \.self) { day in
                let steps = progress.daySteps.indices.contains(day) ? progress.daySteps[day] : nil
                let hit = steps.map { step in target.map { step >= $0 } ?? (step > 0) } ?? false
                VStack(spacing: Theme.Spacing.xxs) {
                    Text("\(day + 1)")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(hit ? Theme.onAccent : Theme.secondary)
                    Text(steps.map { Formats.compact($0) } ?? "–")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(hit ? Theme.onAccent : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                .background(hit ? Theme.mint : Theme.raised, in: .rect(cornerRadius: Theme.Radius.chip))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Day \(day + 1), \(steps.map { "\($0.formatted()) steps" } ?? "not yet")")
            }
        }
        .card()
    }

    private func stateTitle(_ state: ChallengeState) -> String {
        switch state {
        case .active: "Running"
        case .won: "Completed"
        case .missed: "Missed"
        }
    }

    private func join() {
        if let run { context.delete(run) }
        context.insert(ChallengeRun(challengeID: challenge.id, startDay: DateMath.startOfDay(.now)))
        try? context.save()
    }

    private func leave() {
        guard let run else { return }
        context.delete(run)
        try? context.save()
    }
}
