import SwiftUI

/// "Creating a program": four thin bars fill one after another, each counting its own percentage up
/// and showing a tick when done, with Biscuit in a card below. After the second line it pauses to
/// ask the dog's role, as the reference does, then finishes and ends onboarding. With Reduce Motion
/// each line steps straight to full.
struct LoaderStep: View {
    let title: String
    let dog: DogProfile
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: [Double] = Array(repeating: 0, count: OnboardingConfig.loaderLines.count)
    @State private var done: Set<Int> = []
    @State private var asksRole = false
    @State private var roleAnswered = false
    @State private var finished = 0

    /// How many visible steps each line counts up in.
    private static let steps = 25

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .statusBarScrim()
            .scrollIndicators(.hidden)
        }
        .sensoryFeedback(.success, trigger: finished)
        .centeredCard(isPresented: $asksRole) {
            RoleSheet { role in
                model.setAnswer(role, for: DogProfile.Key.role)
                Task {
                    // Lets the picked row show its check before the card closes.
                    try? await Task.sleep(for: .seconds(0.35))
                    roleAnswered = true
                    asksRole = false
                }
            }
        }
        .task { await run() }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.section) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, Theme.Spacing.xl)
            VStack(spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.loaderLines.indices, id: \.self) { index in
                    LoaderLine(title: OnboardingText.fill(OnboardingConfig.loaderLines[index], dog: dog),
                               progress: progress[index], isDone: done.contains(index))
                }
            }
            Spacer(minLength: Theme.Spacing.md)
            VStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .phone, size: Theme.Size.stepArt)
                Text("Biscuit is putting \(dog.name)'s lessons in order")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .card(padding: Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
            Spacer(minLength: Theme.Spacing.md)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func run() async {
        for index in progress.indices {
            if reduceMotion {
                progress[index] = 1
                try? await Task.sleep(for: .seconds(0.6))
            } else {
                // Counts up in small steps so each line's percentage reads like the reference.
                let pause = Motion.loaderLine / Double(Self.steps)
                for step in 1...Self.steps {
                    withAnimation(.smooth(duration: pause)) {
                        progress[index] = Double(step) / Double(Self.steps)
                    }
                    try? await Task.sleep(for: .seconds(pause))
                    if Task.isCancelled { return }
                }
            }
            done.insert(index)
            if index == OnboardingConfig.roleQuestionAfter {
                asksRole = true
                while !roleAnswered {
                    try? await Task.sleep(for: .milliseconds(150))
                    if Task.isCancelled { return }
                }
                try? await Task.sleep(for: .seconds(0.3))
            }
        }
        finished += 1
        try? await Task.sleep(for: .seconds(0.5))
        onNext()
    }
}
