import SwiftData
import SwiftUI

/// One challenge day: the topic, the prompt, a short note, pointers and examples.
/// "Write my answer" opens the editor with the prompt; saving completes the day.
struct ChallengeDayView: View {
    let challenge: Challenge
    let day: Int
    @Query(sort: \ChallengeRun.startedAt, order: .reverse) private var runs: [ChallengeRun]
    @State private var draft: EntryDraft?

    var body: some View {
        let content = challenge.days[min(max(day - 1, 0), challenge.days.count - 1)]
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("DAY \(day) OF \(challenge.days.count) · \(content.topic.uppercased())")
                        .font(Theme.Typeface.label)
                        .tracking(1)
                        .foregroundStyle(Theme.accent)
                    Text(content.prompt)
                        .font(Theme.Typeface.prompt)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(content.note)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Theme.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.Pastel.butter, in: .rect(cornerRadius: Theme.Radius.card))
                list(title: "Pointers", symbol: "lightbulb", items: content.pointers)
                list(title: "Examples", symbol: "quote.opening", items: content.examples)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Backdrop())
        .safeAreaInset(edge: .bottom) { action(prompt: content.prompt) }
        .navigationTitle("Day \(day)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { draft in
            EntryEditor(draft: draft)
        }
    }

    private var run: ChallengeRun? {
        runs.first { $0.challengeID == challenge.id && $0.stoppedAt == nil }
    }

    @ViewBuilder private func action(prompt: String) -> some View {
        VStack {
            if let run, day <= run.daysDone {
                Label("Day \(day) completed", systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.success)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            } else if let run, run.openDay() == day {
                PrimaryButton(title: "Write my answer", systemImage: "pencil.line") {
                    draft = EntryDraft(prompt: prompt, challengeID: challenge.id, challengeDay: day)
                }
            } else if run == nil {
                Text("Accept the challenge to start Day 1.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            } else {
                Label("Unlocks on a later day", systemImage: "lock")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func list(title: String, symbol: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Circle().fill(Theme.accent).frame(width: 6, height: 6)
                        .accessibilityHidden(true)
                    Text(item)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
