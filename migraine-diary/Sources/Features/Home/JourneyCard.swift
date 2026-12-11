import SwiftUI

/// A short checklist with a percentage. Each open item takes you to where it gets done.
struct JourneyCard: View {
    let hasRecords: Bool
    /// Brings the questions card into view (and back, if it was hidden).
    let onQuestions: () -> Void

    @Environment(AppModel.self) private var model
    @State private var exporting = false
    @State private var remindersOpen = false

    private func isDone(_ step: JourneyStep) -> Bool {
        switch step {
        case .firstRecord: hasRecords
        case .questions: HomeQuestion.all.allSatisfy { model.answers[$0.id] != nil }
        case .reminder: model.reminders.dailyOn
        case .reports: model.viewedReports
        case .doctorReport: model.madeReport
        }
    }

    private var fraction: Double {
        Double(JourneyStep.allCases.filter(isDone).count) / Double(JourneyStep.allCases.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Your first steps")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.numericText())
            }
            Capsule()
                .fill(Theme.track)
                .frame(height: Theme.Size.progressBar)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule().fill(Theme.accent).frame(width: proxy.size.width * fraction)
                    }
                }
                .accessibilityHidden(true)
            ForEach(JourneyStep.allCases) { step in
                let done = isDone(step)
                Button {
                    open(step)
                } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: done ? "checkmark.circle.fill" : step.symbol)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(done ? Theme.positive : Theme.accent)
                            .frame(width: Theme.Size.iconWell)
                            .contentTransition(.symbolEffect(.replace))
                        Text(step.title)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(done ? Theme.muted : Theme.ink)
                            .strikethrough(done, color: Theme.faint)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        if !done {
                            Image(systemName: "chevron.right")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.faint)
                        }
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .disabled(done)
                .accessibilityAddTraits(done ? .isSelected : [])
                .accessibilityValue(done ? "Done" : "Not done")
            }
        }
        .card(padding: Theme.Spacing.lg)
        .motion(Motion.value, value: fraction)
        .sensoryFeedback(.success, trigger: fraction) { old, new in new > old }
        .sheet(isPresented: $exporting) { ExportSheet() }
        .navigationDestination(isPresented: $remindersOpen) { RemindersView() }
    }

    private func open(_ step: JourneyStep) {
        switch step {
        case .firstRecord: model.startLog()
        case .questions: onQuestions()
        case .reminder: remindersOpen = true
        case .reports: model.tab = .reports
        case .doctorReport: exporting = true
        }
    }
}
