import SwiftUI

/// "Your personalized plan": the long sales page after the quiz. Also reopened from locked features
/// with a discount badge and a close button.
struct ProgramPage: View {
    let answers: QuizAnswers
    var badge: String?
    var onClose: (() -> Void)?
    /// Nil on the Coach tab, where the program is the page itself and there is nothing to continue to.
    var onContinue: (() -> Void)?
    @State private var week: Int? = 0
    @State private var recipe: Int? = 0

    private let weeks = [
        ("spot-water-salad", "You'll feel better and start building healthier habits."),
        ("spot-trophy", "You'll notice the first changes in your body."),
        ("spot-carrot-rice", "Healthy habits start to feel like second nature."),
        ("spot-scale", "Your first results show on the scale. Well done!"),
    ]

    private var goalLine: String {
        if answers.goal.asksTargetWeight, let target = answers.targetKg {
            return "to reach \(answers.weightText(target)) for good"
        }
        return "to eat better, for good"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                hero
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    section("Advice to reach your goal") {
                        carousel(count: weeks.count, position: $week, width: 0.86) { index in
                            WeekCard(week: index + 1, art: weeks[index].0, text: weeks[index].1)
                        }
                        .frame(height: 130)
                        PageDots(count: weeks.count, current: week ?? 0).frame(maxWidth: .infinity)
                    }
                    section("Healthy recipes you'll love") {
                        carousel(count: Recipe.samples.count, position: $recipe, width: 0.86) { index in
                            RecipeCard(recipe: Recipe.samples[index])
                        }
                        .frame(height: 250)
                        PageDots(count: Recipe.samples.count, current: recipe ?? 0).frame(maxWidth: .infinity)
                    }
                    section("A coach in your pocket") {
                        VStack(spacing: Theme.Spacing.md) {
                            Text("Berry nudges you with tips and small wins, right when you need them.")
                                .font(Theme.Typeface.lead)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                            HStack(spacing: Theme.Spacing.xs) {
                                ForEach(0..<9, id: \.self) { _ in
                                    Image(systemName: "heart.fill").foregroundStyle(Theme.protein.opacity(0.7))
                                }
                            }
                            .accessibilityHidden(true)
                        }
                        .padding(Theme.Spacing.lg)
                        .frame(maxWidth: .infinity)
                        .background(Theme.blush, in: .rect(cornerRadius: Theme.Radius.panel))
                    }
                    section("Tools to see your progress") {
                        VStack(spacing: Theme.Spacing.md) {
                            MacroTrackBar()
                            Text("Nice! You're on track. Keep going and you'll see results in no time.")
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                        }
                        .padding(Theme.Spacing.lg)
                        .background(Theme.lemon, in: .rect(cornerRadius: Theme.Radius.panel))
                    }
                    section("Common questions") {
                        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                            ForEach(Self.faq, id: \.0) { item in
                                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                    Text(item.0).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                    Text(item.1).font(Theme.Typeface.body).foregroundStyle(Theme.body)
                                }
                                Divider()
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xl)
                .background(Theme.paper, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.panel, topTrailingRadius: Theme.Radius.panel))
            }
        }
        .background(alignment: .top) { Theme.skyTint.frame(height: 600).ignoresSafeArea() }
        .background(Theme.paper.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let onContinue {
                Button("Continue", action: onContinue)
                    .buttonStyle(.primary)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper], startPoint: .top, endPoint: .center))
            }
        }
        .overlay(alignment: .topLeading) {
            if let onClose {
                Button("Close", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly)
                    .font(.title3)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .padding(.leading, Theme.Spacing.xs)
            }
        }
    }

    private var hero: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Art("spot-clipboard", height: 170)
            Text("Your personalized plan")
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(goalLine)
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.ink)
            if let badge {
                Text(badge)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.leaf, in: .rect(cornerRadius: Theme.Radius.tile))
            }
            Text("We built this plan from your answers. Here's what you get.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            Image(systemName: "chevron.down")
                .foregroundStyle(Theme.muted)
                .padding(.top, Theme.Spacing.xs)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xxl)
        .padding(.bottom, Theme.Spacing.xl)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func carousel(count: Int, position: Binding<Int?>, width: Double,
                          @ViewBuilder item: @escaping (Int) -> some View) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: Theme.Spacing.sm) {
                ForEach(0..<count, id: \.self) { index in
                    item(index)
                        .containerRelativeFrame(.horizontal) { length, _ in length * width }
                        .id(index)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: position)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    static let faq: [(String, String)] = [
        ("How is my plan made?", "From the quiz you just took: your goal, body, pace and habits set your daily calories, your macros and the tips you'll see first."),
        ("Do I have to give up foods I love?", "No. Nothing is off-limits. You log what you eat and the plan helps you fit it into your day."),
        ("Can I cancel?", "Yes, any time, in two taps from your App Store subscription settings."),
    ]
}
