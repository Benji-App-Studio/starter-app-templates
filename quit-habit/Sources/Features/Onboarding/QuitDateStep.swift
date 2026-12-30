import SwiftUI

/// "What is your quit date?" — the chosen moment in an outlined field, set on a date and time wheel
/// docked at the bottom, with "Previous year" and "Now" shortcuts above it.
struct QuitDateStep: View {
    let flow: OnboardingFlow
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var date = Date.now
    @State private var openedAt = Date.now

    private var range: ClosedRange<Date> { (flow.draft.timing ?? .now).range(now: openedAt) }
    private var isNow: Bool { abs(date.timeIntervalSince(openedAt)) < 60 }

    var body: some View {
        QuizPage(question: "What is your quit date?", onContinue: submit) {
            Text(isNow ? "Now" : date.formatted(date: .abbreviated, time: .shortened))
                .font(Theme.Typeface.entry)
                .foregroundStyle(Theme.accentInk)
                .multilineTextAlignment(.center)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(Theme.Scale.label)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.field)
                .selectionOutline(true)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: date)
                .accessibilityHidden(true)
                .gust(1)
        } dock: {
            WheelDock(
                leadingTitle: canGoBackYear ? "Previous year" : nil,
                onLeading: previousYear,
                trailingTitle: range.contains(openedAt) ? "Now" : nil,
                onTrailing: { date = openedAt }
            ) {
                DatePicker("Quit date", selection: $date, in: range, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
            }
        }
        .sensoryFeedback(.selection, trigger: date)
        .onAppear(perform: load)
    }

    private var canGoBackYear: Bool {
        guard let earlier = Calendar.current.date(byAdding: .year, value: -1, to: date) else { return false }
        return range.contains(earlier)
    }

    private func previousYear() {
        if let earlier = Calendar.current.date(byAdding: .year, value: -1, to: date), range.contains(earlier) {
            date = earlier
        }
    }

    private func load() {
        openedAt = .now
        date = flow.draft.quitDate ?? (flow.draft.timing ?? .now).defaultDate(now: openedAt)
    }

    private func submit() {
        flow.draft.quitDate = isNow ? .now : date
        onContinue()
    }
}
