import SwiftData
import SwiftUI

/// After ending a fast: start, end, total, the streak, "How do you feel?" and Finish. A reached
/// goal opens with Pip celebrating and a success tap.
struct FastSummarySheet: View {
    let fast: Fast
    let streak: Int

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var mood: Int?
    @State private var shown = 0

    private let moods: [(Int, String, String)] = [(1, "Bad", "cloud.rain"), (2, "Meh", "cloud"), (3, "Okay", "cloud.sun"), (4, "Good", "sun.min"), (5, "Great", "sun.max")]
    private var reached: Bool { fast.isGoalReached(at: fast.endedAt ?? .now) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: reached ? .cheer : .water, size: Theme.Size.stepArt)
                Text(reached ? "Goal reached!" : "Fasting summary")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                if reached {
                    Label("+5 stars", systemImage: "star.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onApricot)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.apricot, in: .capsule)
                }
                VStack(spacing: Theme.Spacing.sm) {
                    row("Started", "\(FastFormat.day(fast.startedAt, now: .now)), \(FastFormat.time(fast.startedAt))")
                    row("Ended", fast.endedAt.map { "\(FastFormat.day($0, now: .now)), \(FastFormat.time($0))" } ?? "")
                    Divider()
                    row("Total", FastFormat.duration(fast.duration(at: fast.endedAt ?? .now)))
                    row("Goal", "\(fast.goalHours)h")
                    row("Streak", "\(streak) \(streak == 1 ? "day" : "days")")
                }
                .card()
                VStack(spacing: Theme.Spacing.sm) {
                    Text("How do you feel?").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(moods, id: \.0) { item in
                            Button { mood = item.0 } label: {
                                VStack(spacing: Theme.Spacing.xxs) {
                                    Image(systemName: item.2).font(.title3)
                                    Text(item.1).font(Theme.Typeface.caption)
                                }
                                .foregroundStyle(mood == item.0 ? Theme.onAccent : Theme.ink)
                                .frame(maxWidth: .infinity, minHeight: 60)
                                .background(mood == item.0 ? Theme.accent : Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityAddTraits(mood == item.0 ? .isSelected : [])
                        }
                    }
                    .animation(Motion.quick, value: mood)
                }
                .card()
            }
            .padding(Theme.Spacing.gutter)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Finish", action: finish)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background)
        .presentationDetents([.large])
        .sensoryFeedback(.selection, trigger: mood)
        .sensoryFeedback(.success, trigger: shown)
        .onAppear { if reached { shown += 1 } }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.muted)
            Spacer()
            Text(value).foregroundStyle(Theme.ink).fontWeight(.semibold)
        }
        .font(Theme.Typeface.callout)
    }

    private func finish() {
        fast.mood = mood
        try? context.save()
        dismiss()
    }
}
