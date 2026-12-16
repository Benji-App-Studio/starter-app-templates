import SwiftUI

/// Units: the first-sip screen waits, dimmed, behind a card asking for ml or oz. SKIP (in the
/// top corner, from `OnboardingView`) keeps the default.
struct UnitsStepView: View {
    let onNext: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @Environment(Rewards.self) private var rewards
    @State private var picked: VolumeUnit?
    @State private var shows = false

    var body: some View {
        ZStack(alignment: .bottom) {
            FirstSipStage(critter: rewards.activeCritter)
                .accessibilityHidden(true)
            Theme.scrim
                .ignoresSafeArea()
                .opacity(shows ? 1 : 0)
            card
                .offset(y: shows ? 0 : 400)
        }
        .task {
            try? await Task.sleep(for: .milliseconds(250))
            withAnimation(Motion.sheet) { shows = true }
        }
        .haptic(.selection, trigger: picked, enabled: settings.haptics)
    }

    private var card: some View {
        VStack(spacing: Theme.Spacing.section - Theme.Spacing.xxs) {
            Text("Which units\ndo you use?")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach([VolumeUnit.oz, .ml]) { unit in
                    PillButton(title: unit == .ml ? "ml (millilitres)" : "oz (fluid ounces)",
                               tint: picked == nil || picked == unit ? Theme.accent : Theme.accent.opacity(Theme.Opacity.disabled),
                               foreground: .white, tracking: 0) {
                        choose(unit)
                    }
                    .frame(width: Theme.Size.pillWidth + Theme.Spacing.section)
                }
            }
        }
        .padding(.top, Theme.Spacing.section + Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.section + Theme.Spacing.md)
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity)
        .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card))
        .ignoresSafeArea(edges: .bottom)
    }

    private func choose(_ unit: VolumeUnit) {
        guard picked == nil else { return }
        picked = unit
        settings.unit = unit
        Task {
            try? await Task.sleep(for: Motion.addLinger)
            onNext()
        }
    }
}
