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
    private let ringWidth: CGFloat = 14

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.section) {
                ZStack {
                    Circle().stroke(Theme.well, lineWidth: ringWidth)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                }
                .frame(width: 196, height: 196)
                .padding(.top, Theme.Spacing.xl)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(isDone ? "Your program is ready" : "Building your program, \(Int(progress * 100)) percent")
                .accessibilityAddTraits(.isHeader)

                // The lines light up one by one as the ring passes each quarter.
                VStack(spacing: Theme.Spacing.md) {
                    ForEach(Array(checks.enumerated()), id: \.offset) { index, line in
                        let done = progress >= Double(index + 1) / Double(checks.count)
                        HStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: "checkmark")
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(Theme.done)
                                .opacity(done ? 1 : 0)
                                .accessibilityHidden(true)
                            Text(line)
                                .foregroundStyle(done ? Theme.ink : Theme.muted)
                        }
                        .font(Theme.Typeface.body)
                        .multilineTextAlignment(.center)
                        .animation(Motion.quick, value: done)
                    }
                }

                if isDone, let program = model.recommendedProgram {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text("Recommended for you")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                        Text(program.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text("\(program.dayCount) days · \(model.level.title) level")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.vertical, Theme.Spacing.md)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .frame(maxWidth: .infinity)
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
