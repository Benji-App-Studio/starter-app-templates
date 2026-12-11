import SwiftUI

/// When it started and whether it has ended, with quick picks and a full picker for "Other".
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
        StepPage(question: "When did it start?") {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ChipRow {
                    ChoiceChip(title: "Just now", isSelected: startChoice == .now) { pickStart(.now) }
                    ChoiceChip(title: "1 hour ago", isSelected: startChoice == .hourAgo) { pickStart(.hourAgo) }
                    ChoiceChip(title: "Other", isSelected: startChoice == .other) { pickStart(.other) }
                }
                if startChoice == .other {
                    DatePicker("Started", selection: $draft.start, in: ...Date.now)
                        .datePickerStyle(.compact)
                        .font(Theme.Typeface.callout)
                        .card()
                        .transition(.opacity)
                } else {
                    timeLine("Started", draft.start)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Has it ended?")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                ChipRow {
                    ChoiceChip(title: "Still going", isSelected: endChoice == .ongoing) { pickEnd(.ongoing) }
                    ChoiceChip(title: "Just now", isSelected: endChoice == .now) { pickEnd(.now) }
                    ChoiceChip(title: "Other", isSelected: endChoice == .other) { pickEnd(.other) }
                }
                if endChoice == .other {
                    DatePicker("Ended", selection: $otherEnd, in: draft.start...max(draft.start, Date.now))
                        .datePickerStyle(.compact)
                        .font(Theme.Typeface.callout)
                        .card()
                        .transition(.opacity)
                } else if let end = draft.end {
                    timeLine("Ended", end)
                }
                if !draft.endIsValid {
                    Label("The end needs to come after the start.", systemImage: "exclamationmark.circle")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.negative)
                }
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

    /// Label and time on one line, or stacked when large text would break the time apart.
    private func timeLine(_ label: String, _ date: Date) -> some View {
        let title = Text(label).foregroundStyle(Theme.muted)
        let value = Text(date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
            .foregroundStyle(Theme.ink)
            .monospacedDigit()
        return ViewThatFits(in: .horizontal) {
            HStack {
                title
                Spacer()
                value.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                title
                value
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(Theme.Typeface.callout)
        .card()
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
