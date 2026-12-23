import SwiftUI

/// When it started and whether it has ended: a card for each end with quick picks, and the
/// system date picker for "Other".
/// A short toast says how long it lasted once both ends are set.
struct TimeStep: View {
    @Bindable var draft: LogDraft
    @State private var startChoice: TimeChoice = .now
    @State private var endChoice: TimeChoice = .ongoing
    @State private var otherEnd = Date.now
    @State private var toast: String?
    @State private var prepared = false

    /// Where "Other" first puts the end: an hour after the start, never later than now. A record
    /// for an earlier day then starts from a plain guess instead of lasting until today.
    private static let suggestedLength: TimeInterval = 3600

    var body: some View {
        StepPage(question: "When did it happen?", hint: "Pick a quick time, or set your own.") {
            timeCard(title: "Start", art: "spot-clock") {
                if startChoice == .other {
                    DatePicker("Started", selection: $draft.start, in: ...Date.now)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .transition(.opacity)
                } else {
                    timeValue(draft.start)
                }
            } chips: {
                ChoiceChip(title: "Just now", isSelected: startChoice == .now) { pickStart(.now) }
                ChoiceChip(title: "1 hour ago", isSelected: startChoice == .hourAgo) { pickStart(.hourAgo) }
                ChoiceChip(title: "Other", isSelected: startChoice == .other) { pickStart(.other) }
            }
            timeCard(title: "End", art: "item-rel-sleep") {
                if endChoice == .other {
                    DatePicker("Ended", selection: $otherEnd, in: draft.start...max(draft.start, Date.now))
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .transition(.opacity)
                } else if let end = draft.end {
                    timeValue(end)
                } else {
                    Text("Still going")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.warm)
                }
            } chips: {
                ChoiceChip(title: "Still going", isSelected: endChoice == .ongoing) { pickEnd(.ongoing) }
                ChoiceChip(title: "Just now", isSelected: endChoice == .now) { pickEnd(.now) }
                ChoiceChip(title: "Other", isSelected: endChoice == .other) { pickEnd(.other) }
            }
            if !draft.endIsValid {
                Label("The end needs to come after the start.", systemImage: "exclamationmark.circle")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.negative)
            }
        }
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.accent, in: .capsule)
                    .padding(.bottom, Theme.Spacing.md)
                    .transition(.opacity.combined(with: .offset(y: Motion.rise)))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .motion(Motion.quick, value: startChoice)
        .motion(Motion.quick, value: endChoice)
        .motion(Motion.screen, value: toast)
        .sensoryFeedback(.selection, trigger: startChoice)
        .sensoryFeedback(.selection, trigger: endChoice)
        .onAppear(perform: prepare)
        .onChange(of: otherEnd) { _, value in
            guard endChoice == .other else { return }
            draft.end = value
            showDuration()
        }
        .task(id: toast) {
            guard toast != nil else { return }
            try? await Task.sleep(for: Motion.toastHold)
            toast = nil
        }
    }

    /// One end of the attack on its own card: a small picture, the label and the time, then the
    /// quick picks underneath.
    private func timeCard<Value: View, Chips: View>(title: String, art: String,
                                                     @ViewBuilder value: () -> Value,
                                                     @ViewBuilder chips: () -> Chips) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                Image(decorative: art)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.xs)
                    .frame(width: Theme.Size.iconWell + Theme.Spacing.xs, height: Theme.Size.iconWell + Theme.Spacing.xs)
                    .background(Theme.plate, in: .circle)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(title)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    value()
                }
                Spacer(minLength: 0)
            }
            ChipRow { chips() }
        }
        .card()
        .accessibilityElement(children: .contain)
    }

    /// The day and time, kept whole; it wraps instead of breaking "PM" away at large text.
    private func timeValue(_ date: Date) -> some View {
        Text(date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
            .font(Theme.Typeface.title3)
            .foregroundStyle(Theme.ink)
            .monospacedDigit()
            .fixedSize(horizontal: false, vertical: true)
    }

    /// An existing record opens on "Other" so its own times show.
    private func prepare() {
        guard !prepared else { return }
        prepared = true
        if abs(draft.start.timeIntervalSinceNow) > 120 { startChoice = .other }
        if let end = draft.end {
            otherEnd = end
            endChoice = .other
        }
    }

    private func pickStart(_ choice: TimeChoice) {
        startChoice = choice
        switch choice {
        case .now: draft.start = .now
        case .hourAgo: draft.start = .now.addingTimeInterval(-3600)
        default: break
        }
        if let end = draft.end, end < draft.start { draft.end = draft.start }
        showDuration()
    }

    private func pickEnd(_ choice: TimeChoice) {
        endChoice = choice
        switch choice {
        case .ongoing: draft.end = nil
        case .now: draft.end = .now
        case .other:
            otherEnd = draft.end ?? min(draft.start.addingTimeInterval(Self.suggestedLength), .now)
            draft.end = otherEnd
        case .hourAgo: break
        }
        showDuration()
    }

    private func showDuration() {
        guard let end = draft.end, draft.endIsValid else { return }
        toast = "Lasted \(DurationText.short(end.timeIntervalSince(draft.start)))"
    }
}
