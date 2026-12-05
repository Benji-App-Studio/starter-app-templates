import SwiftUI

/// The full-colour page that closes each quiz section. Every number on it comes from the answers
/// or the library; there are no made-up statistics.
struct InterstitialStep: View {
    let page: OnboardingInterstitial
    let title: String
    let dog: DogProfile
    let onNext: () -> Void

    static func fill(for page: OnboardingInterstitial) -> Color {
        switch page {
        case .goodCompany: Theme.caramelSoft
        case .progress: Theme.mintSoft
        case .almostReady: Theme.sky
        }
    }

    private var fill: Color { Self.fill(for: page) }
    private var lessonCount: Int { Library.courses.reduce(0) { $0 + $1.lessons.count } }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .statusBarScrim(fill)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onNext)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(fill)
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.md)
            visual
            VStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink.opacity(0.8))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.md)
        }
    }

    private var message: String {
        switch page {
        case .goodCompany:
            "\(AppConfig.name) has \(lessonCount) written lessons and \(Library.commands.count) commands, ordered for dogs like \(dog.name): \(dog.breed), \(dog.ageBracket.lowercased())."
        case .progress:
            "Short sessions add up. Each plan step takes a few minutes, and commands \(dog.name) already knows are marked as mastered."
        case .almostReady:
            "Here's what goes into it. You can change any answer later in \(dog.name)'s profile."
        }
    }

    @ViewBuilder private var visual: some View {
        switch page {
        case .goodCompany:
            Mascot(pose: .celebrate, size: Theme.Size.heroArt)
        case .progress:
            ProgressCurve(known: dog.knownCommands.count, total: Library.commands.count)
                .padding(.horizontal, Theme.Spacing.gutter)
        case .almostReady:
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .reading, size: Theme.Size.stepArt)
                HStack(spacing: Theme.Spacing.sm) {
                    PlanFact(value: "\(dog.issues.count)", label: dog.issues.count == 1 ? "goal" : "goals")
                    PlanFact(value: "\(dog.knownCommands.count)", label: "known")
                    PlanFact(value: "\(dog.dailyGoal)", label: "steps a day")
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
        }
    }
}
