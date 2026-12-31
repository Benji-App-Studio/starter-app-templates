import SwiftUI

/// Your plan: the mat of your program rolls out, one stripe for each day, with the reasons for it.
struct PlanPanel: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var unrolled = 0.0

    var body: some View {
        let program = model.recommendedProgram ?? model.startProgram
        PanelLayout(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                WrittenText(text: "Your plan")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                WrittenText(text: program.title, delay: 0.25)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(program.dayCount) days, about \(program.averageMinutes(at: model.level)) min a day")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .risesIn(4)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            ProgramMat(program: program, completed: [], height: 64, unrolled: unrolled)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(Array(reasons(for: program).enumerated()), id: \.element) { index, reason in
                    IconLine(symbol: reason.symbol, text: reason.text)
                        .risesIn(index + 6)
                }
            }
            .card()
        } buttons: {
            PrimaryButton(title: "Continue", action: onDone)
                .risesIn(10)
        }
        .onAppear {
            model.level = model.suggestedLevel
            guard !reduceMotion else { return unrolled = 1 }
            withAnimation(Motion.unroll.delay(0.45)) { unrolled = 1 }
        }
    }

    /// Only what your answers really change.
    private func reasons(for program: StretchProgram) -> [PlanReason] {
        var reasons: [PlanReason] = []
        if let first = program.days.first?.stretchClass {
            reasons.append(PlanReason(symbol: "play.circle", text: "Day 1 is \(first.title), \(first.minutes(at: model.level)) min."))
        }
        reasons.append(PlanReason(symbol: "timer", text: "You start at \(model.level.title). \(model.level.detail)."))
        if model.routine == .office {
            reasons.append(PlanReason(symbol: "desktopcomputer", text: "Desk breaks for your working day wait on Home."))
        } else if model.exercise?.isActive == true {
            reasons.append(PlanReason(symbol: "figure.run", text: "Classes for tired muscles wait on Home."))
        }
        return reasons
    }
}
