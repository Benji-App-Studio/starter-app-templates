import SwiftUI

/// "What is your quit date?" — the chosen moment in large type over a date and time wheel.
struct QuitDateStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void
    @State private var date = Date.now
    @State private var openedAt = Date.now

    var body: some View {
        let timing = flow.draft.timing ?? .now
        QuizPage(question: "What is your quit date?", onContinue: submit) {
            VStack(spacing: Theme.Spacing.md) {
                Text(label)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(Theme.Spacing.md)
                    .selectionOutline(true)
                    .contentTransition(.numericText())
                    .accessibilityHidden(true)
                DatePicker("Quit date", selection: $date, in: timing.range(now: openedAt), displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
            }
        }
        .onAppear(perform: load)
    }

    private var label: String {
        abs(date.timeIntervalSince(openedAt)) < 60 ? "Now" : date.formatted(date: .abbreviated, time: .shortened)
    }

    private func load() {
        openedAt = .now
        date = flow.draft.quitDate ?? (flow.draft.timing ?? .now).defaultDate(now: openedAt)
    }

    private func submit() {
        flow.draft.quitDate = abs(date.timeIntervalSince(openedAt)) < 60 ? .now : date
        onContinue()
    }
}
