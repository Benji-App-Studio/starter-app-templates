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
        case .goodCompany: Theme.sectionCaramel
        case .progress: Theme.sectionMint
        case .almostReady: Theme.sectionSky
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
            PrimaryButton(title: "Continue", fill: Theme.paper, ink: Theme.onPaper, showsChevron: true, action: onNext)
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
                highlightedTitle
                    .font(Theme.Typeface.title)
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(.white.opacity(0.92))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.gutter)
            facts
            Spacer(minLength: Theme.Spacing.md)
        }
    }

    /// The title with the dog's name in the warm yellow, as the reference highlights it.
    private var highlightedTitle: Text {
        guard !dog.name.isEmpty, let range = title.range(of: dog.name) else { return Text(title) }
        let name = Text(dog.name).foregroundStyle(Theme.sun)
        return Text("\(String(title[..<range.lowerBound]))\(name)\(String(title[range.upperBound...]))")
    }

    private var message: String {
        switch page {
        case .goodCompany:
            "\(AppConfig.name) has \(lessonCount) written lessons and \(Library.commands.count) commands, ordered for dogs like \(dog.name): \(dog.breed), \(dog.ageBracket.lowercased())."
        case .progress:
            "Short sessions add up. Each plan step takes a few minutes, and commands \(dog.name) already knows are marked as mastered."
        case .almostReady:
            "You can change any answer later in \(dog.name)'s profile."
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
            Mascot(pose: .reading, size: Theme.Size.heroArt)
        }
    }

    /// The facts under the title on the "almost ready" page.
    @ViewBuilder private var facts: some View {
        if page == .almostReady {
            VStack(spacing: Theme.Spacing.sm) {
                PlanFact(value: "\(dog.issues.count)",
                         label: dog.issues.count == 1 ? "behaviour goal in the plan" : "behaviour goals in the plan")
                PlanFact(value: "\(dog.knownCommands.count)",
                         label: dog.knownCommands.count == 1 ? "command \(dog.name) already knows" : "commands \(dog.name) already knows")
                PlanFact(value: "\(dog.dailyGoal)",
                         label: dog.dailyGoal == 1 ? "plan step a day, a few minutes each" : "plan steps a day, a few minutes each")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
    }
}
