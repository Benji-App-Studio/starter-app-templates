import SwiftUI

/// Three pages after the funnel: the daily goal with its macros, then two tips on how logging works.
struct DailyGoalView: View {
    @Environment(AppModel.self) private var model
    @State private var page = 0
    @State private var revealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                goalPage.tag(0)
                tipPage(art: "food-banana", title: "Log what you eat",
                        body: "Search a food, pick a portion, done. Every meal you log fills your day.").tag(1)
                tipPage(art: "spot-carrot-rice", title: "Fill your circle",
                        body: "Aim to close your ring by evening without going far past it. Berry cheers each meal.").tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            PageDots(count: 3, current: page)
                .padding(.vertical, Theme.Spacing.sm)
            Button(page < 2 ? "Next" : "Let's go") {
                if page < 2 {
                    withAnimation(Motion.step) { page += 1 }
                } else {
                    model.funnel = .firstMeal
                }
            }
            .buttonStyle(.primary)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .background(LinearGradient(colors: [Theme.skyTint, Theme.paper], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .overlay { if page == 0 && revealed { Confetti() } }
        .task {
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(Motion.ring(reduceMotion: reduceMotion)) { revealed = true }
        }
    }

    private var goalPage: some View {
        let macros = model.macroTargets
        return ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Your daily goal")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, Theme.Spacing.xl)
                ZStack {
                    Circle().stroke(Theme.track, lineWidth: 14)
                    Circle()
                        .trim(from: 0, to: revealed ? 1 : 0)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text(model.dailyTarget, format: .number)
                            .font(Theme.Typeface.bigNumber)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text("Cal / day")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }
                .frame(width: Theme.Size.ring, height: Theme.Size.ring)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(model.dailyTarget) calories a day")
                MacroRingRow(count: 4) {
                    MacroRing(label: "Carbs", grams: Int(macros.carbs), color: Theme.carbs, progress: revealed ? 1 : 0)
                    MacroRing(label: "Protein", grams: Int(macros.protein), color: Theme.protein, progress: revealed ? 1 : 0)
                    MacroRing(label: "Fat", grams: Int(macros.fat), color: Theme.fat, progress: revealed ? 1 : 0)
                    MacroRing(label: "Fiber", grams: Int(macros.fiber), color: Theme.fiber, progress: revealed ? 1 : 0)
                }
                CampScene()
                    .frame(height: 160)
                    .overlay(alignment: .bottomLeading) {
                        Art("berry-relax", height: 90).padding(.leading, Theme.Spacing.lg)
                    }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func tipPage(art: String, title: String, body: String) -> some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.xl)
            Art(art, height: 200)
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(body)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
