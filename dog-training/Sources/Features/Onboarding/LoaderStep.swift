import SwiftUI

/// "Creating a program": four lines fill one after another with a running percentage. After the
/// second line it pauses to ask the dog's role, as the reference does, then finishes and ends
/// onboarding. With Reduce Motion the lines step to full without sliding.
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

    private var total: Int {
        Int(progress.reduce(0, +) / Double(progress.count) * 100)
    }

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
        .sheet(isPresented: $asksRole) {
            RoleSheet { role in
                model.setAnswer(role, for: DogProfile.Key.role)
                roleAnswered = true
                asksRole = false
            }
            .interactiveDismissDisabled()
        }
        .task { await run() }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.md)
            Mascot(pose: .phone, size: Theme.Size.stepArt)
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityAddTraits(.isHeader)
            Text("\(total)%")
                .font(Theme.Typeface.timer.monospacedDigit())
                .foregroundStyle(Theme.accent)
                .contentTransition(.numericText(value: Double(total)))
                .dynamicTypeSize(...Theme.denseTypeLimit)
            VStack(spacing: Theme.Spacing.md) {
                ForEach(OnboardingConfig.loaderLines.indices, id: \.self) { index in
                    LoaderLine(title: OnboardingText.fill(OnboardingConfig.loaderLines[index], dog: dog),
                               progress: progress[index], isDone: done.contains(index))
                }
            }
            .card(padding: Theme.Spacing.lg)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.md)
        }
    }

    private func run() async {
        for index in progress.indices {
            if reduceMotion {
                progress[index] = 1
                try? await Task.sleep(for: .seconds(0.6))
            } else {
                withAnimation(.smooth(duration: Motion.loaderLine)) { progress[index] = 1 }
                try? await Task.sleep(for: .seconds(Motion.loaderLine))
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
