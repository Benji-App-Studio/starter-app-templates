import SwiftUI

/// "There is no one-size-fits-all diet": a generic plan's yo-yo line against your steady one.
struct DietChartStep: View {
    let context: QuizContext
    @State private var drawn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        QuizPage(section: context.step.section, progress: context.progress,
                 background: context.step.section?.tint ?? Theme.paper) {
            Text("There is no one-size-fits-all diet.")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            YoYoChart(progress: drawn ? 1 : 0)
                .frame(height: 220)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.sheet))
            Text("\(AppConfig.name) finds what works for you, so you reach your goal and stay there.")
                .font(Theme.Typeface.lead)
                .foregroundStyle(Theme.body)
        } bar: {
            BottomActionBar(title: "Next", onBack: context.back, onPrimary: context.next)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .smooth(duration: 1.2)) { drawn = true }
        }
    }
}
