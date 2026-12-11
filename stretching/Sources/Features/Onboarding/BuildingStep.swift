import SwiftUI

/// Step 14: the ring fills while Noa works through your answers, then your program is named.
/// The level is set here from your answers, and can be changed later in Profile.
struct BuildingStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress = 0.0

    private let checks = [
        "Determining your level",
        "Analyzing your goals",
        "Adapting the program to your lifestyle",
        "Your program is ready",
    ]

    private var isDone: Bool { progress >= 1 }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Text(isDone ? "Your program is ready" : "Building your program")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)

                ZStack {
                    Circle().stroke(Theme.well, lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(progress * 100))%")
                        .font(Theme.Typeface.timer)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .dynamicTypeSize(...Theme.denseTypeLimit)
                }
                .frame(width: 180, height: 180)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Building, \(Int(progress * 100)) percent")

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(Array(checks.enumerated()), id: \.offset) { index, line in
                        let done = progress >= Double(index + 1) / Double(checks.count)
                        Label {
                            Text(line).foregroundStyle(done ? Theme.ink : Theme.muted)
                        } icon: {
                            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(done ? Theme.done : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        .font(Theme.Typeface.body)
                    }
                }
                .card()

                if isDone, let program = model.recommendedProgram {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Recommended for you")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                        Text(program.title)
                            .font(Theme.Typeface.section)
                            .foregroundStyle(Theme.ink)
                        Text("\(program.dayCount) days · \(model.level.title) level")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Get my program", isEnabled: isDone) { model.chatStep = .trial }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .sensoryFeedback(.success, trigger: isDone) { _, new in new }
        .task { await build() }
    }

    /// Fills the ring in four beats, one per line of the checklist.
    private func build() async {
        model.level = model.suggestedLevel
        guard progress < 1 else { return }
        let beats = 20
        for beat in 1...beats {
            try? await Task.sleep(for: .seconds(Motion.building / Double(beats)))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.animation(Motion.value, reduceMotion: reduceMotion)) {
                progress = Double(beat) / Double(beats)
            }
        }
    }
}
