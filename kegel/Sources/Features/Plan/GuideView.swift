import SwiftData
import SwiftUI

/// "How are Kegels done?": three short pages, then the step is ticked.
struct GuideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var page = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pages: [(art: String, title: String, body: String)] = [
        ("artArm", "1. Find the muscle",
         "It's the one you'd use to stop urine midstream or hold in gas. You should feel a lift between your legs, not in your buttocks or belly."),
        ("artKegel", "2. Squeeze and lift",
         "Tighten and draw the muscle up and in. Keep your belly, thighs and buttocks relaxed, and keep breathing normally."),
        ("artBreath", "3. Let go completely",
         "Release fully before the next squeeze. The relax phase is as important as the squeeze. Your player tells you when to do each."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: PlanStep.guide.title) { dismiss() }
            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                            ArtPlate(name: item.art, height: Theme.Size.heroArt)
                            StepHeader(title: item.title, subtitle: item.body)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            PageDots(count: pages.count, current: page)
            PrimaryButton(title: page < pages.count - 1 ? "Next" : "Got it") {
                if page < pages.count - 1 {
                    withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { page += 1 }
                } else {
                    StepMarker.mark(.guide, in: context)
                    dismiss()
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: page)
    }
}
