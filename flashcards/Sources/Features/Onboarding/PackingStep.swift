import SwiftData
import SwiftUI

/// The last page: the answers become an app. Cards drop into the box, and three lines say what was set
/// up. Then the app opens.
struct PackingStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let flow: OnboardingFlow
    @State private var isPacked = false
    @State private var isBanded = false
    @State private var shown = 0

    private var cover: DeckCover {
        StarterDecks.all.first { flow.pickedDecks.contains($0.id) }?.cover ?? .first
    }

    private var name: String {
        StarterDecks.all.first { flow.pickedDecks.contains($0.id) }?.title ?? OnboardingConfig.firstDeckName
    }

    private var lines: [String] {
        let boxes = flow.boxCount == 0 ? "Your shelf is ready for the first box"
            : "\(flow.boxCount == 1 ? "1 box" : "\(flow.boxCount) boxes") with \(flow.cardCount == 1 ? "1 card" : "\(flow.cardCount) cards")"
        let reminder = model.remindersOn ? "A nudge at \(model.reminderTime.formatted(date: .omitted, time: .shortened))" : "No reminders"
        return [boxes, "\(model.dailyGoal) cards a day", reminder]
    }

    var body: some View {
        OnboardingPage(title: "Packing your things") {
            VStack(spacing: Theme.Spacing.section) {
                PackedBox(cover: cover, title: name, width: 170, isPacked: isPacked, isBanded: isBanded, band: "Yours")
                    .padding(.top, Theme.Spacing.lg)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(lines.indices, id: \.self) { index in
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .heavy))
                                .foregroundStyle(Theme.success)
                                .mask(alignment: .leading) { Rectangle().frame(width: index < shown ? 20 : 0) }
                                .frame(width: 22)
                                .accessibilityHidden(true)
                            Text(lines[index])
                                .foregroundStyle(index < shown ? Theme.ink : Theme.muted)
                        }
                        .font(Theme.Typeface.headline)
                    }
                }
            }
        }
        .haptic(.impact(weight: .light), trigger: shown)
        .haptic(.impact(weight: .medium), trigger: isBanded)
        .task { await pack() }
    }

    private func pack() async {
        flow.install(in: context)
        await Reminders.refresh(in: context, model: model)
        try? await Task.sleep(for: Motion.beforeMoment)
        withAnimation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion)) { isPacked = true }
        for index in lines.indices {
            try? await Task.sleep(for: Motion.betweenLines)
            withAnimation(Motion.step) { shown = index + 1 }
        }
        withAnimation(Motion.reduced(Motion.band, reduceMotion: reduceMotion)) { isBanded = true }
        try? await Task.sleep(for: Motion.beforeOpening)
        model.onboardingDone = true
    }
}
