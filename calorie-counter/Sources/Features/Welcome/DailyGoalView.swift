import SwiftUI

/// Three beats on one scene after the funnel: the daily goal on an empty ring, then the ring filling
/// as three meals tick off, then "Great day!". Only the words and the ring change; the camp stays.
struct DailyGoalView: View {
    @Environment(AppModel.self) private var model
    @State private var step = 0
    @State private var revealed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let titles = [
        "Here's your daily nutritional goal",
        "Log your foods to reach your daily goal",
        "It's easy and fun! Just fill your circle",
    ]
    @ScaledMetric(relativeTo: .largeTitle) private var ringSize: CGFloat = 132

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Text(titles[step])
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.xl)
                    .id(step)
                    .transition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                ring
                if step == 0 {
                    macros.transition(.opacity)
                } else {
                    VStack(spacing: Theme.Spacing.sm) {
                        foods
                        if step == 2 {
                            Text("Great day!")
                                .font(Theme.Typeface.lead.weight(.semibold))
                                .foregroundStyle(Theme.leaf)
                                .transition(.opacity)
                        }
                    }
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                CampScene()
                    .frame(height: 110)
                    .overlay(alignment: .bottomLeading) {
                        Art("berry-relax", height: 84).padding(.leading, Theme.Spacing.lg)
                    }
                Button("Next") {
                    if step < 2 {
                        withAnimation(reduceMotion ? nil : Motion.step) { step += 1 }
                    } else {
                        model.funnel = .firstMeal
                    }
                }
                .buttonStyle(.primary)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.paper)
            }
        }
        .background(LinearGradient(colors: [Theme.skyTint, Theme.blush, Theme.paper],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .overlay { if step == 2 { Confetti() } }
        .sensoryFeedback(.success, trigger: step == 2)
        .task {
            try? await Task.sleep(for: .milliseconds(300))
            revealed = true
        }
    }

    /// The goal on a white disc. Empty at first; it fills green once the meals are in.
    private var ring: some View {
        ZStack {
            Circle().fill(Theme.surface)
            Circle().stroke(Theme.mint, lineWidth: 10)
            Circle()
                .trim(from: 0, to: step >= 1 ? 1 : 0)
                .stroke(Theme.leaf, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.ring(reduceMotion: reduceMotion), value: step)
            VStack(spacing: 0) {
                Text(model.dailyTarget, format: .number)
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text("Calorie goal")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .padding(Theme.Spacing.md)
        }
        .frame(width: min(ringSize, 220), height: min(ringSize, 220))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calorie goal, \(model.dailyTarget) a day")
    }

    private var macros: some View {
        let macros = model.macroTargets
        return MacroRingRow(count: 4) {
            MacroRing(label: "Fat", grams: Int(macros.fat), color: Theme.fat, progress: revealed ? 1 : 0)
            MacroRing(label: "Protein", grams: Int(macros.protein), color: Theme.protein, progress: revealed ? 1 : 0)
            MacroRing(label: "Carbs", grams: Int(macros.carbs), color: Theme.carbs, progress: revealed ? 1 : 0)
            MacroRing(label: "Fiber", grams: Int(macros.fiber), color: Theme.fiber, progress: revealed ? 1 : 0)
        }
        .animation(Motion.ring(reduceMotion: reduceMotion), value: revealed)
    }

    /// Three meals in round tiles, each with a green tick, standing for a logged day.
    private var foods: some View {
        HStack(spacing: Theme.Spacing.md) {
            ForEach(["food-banana", "spot-water-salad", "food-burger"], id: \.self) { art in
                Art(art, height: 40)
                    .frame(width: 64, height: 64)
                    .background(Theme.surface, in: .circle)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white, Theme.tick)
                            .offset(x: 4, y: -4)
                    }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three meals logged")
    }
}
