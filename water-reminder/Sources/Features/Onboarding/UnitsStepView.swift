import SwiftUI

/// Units: the character waits behind a dimmed card asking for ml or oz. SKIP keeps the default.
struct UnitsStepView: View {
    let onNext: () -> Void

    @Environment(HydrationSettings.self) private var settings
    @State private var picked: VolumeUnit?

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack {
                Spacer()
                Image("pip-face")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: Theme.Size.onboardingCharacter)
                    .accessibilityHidden(true)
                Spacer()
                Spacer()
            }
            .frame(maxWidth: .infinity)
            Theme.scrim.ignoresSafeArea()
            VStack(spacing: Theme.Spacing.md) {
                Text("Which units do you use?")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.xl)
                ForEach(VolumeUnit.allCases) { unit in
                    QuizOption(title: unit == .ml ? "Millilitres (ml)" : "Fluid ounces (oz)",
                               symbol: unit == .ml ? "drop" : "drop.halffull",
                               isSelected: (picked ?? settings.unit) == unit && picked != nil) {
                        guard picked == nil else { return }
                        picked = unit
                        settings.unit = unit
                        Task {
                            try? await Task.sleep(for: Motion.addLinger)
                            onNext()
                        }
                    }
                }
                TextAction(title: "SKIP", action: onNext)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
            .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
            .ignoresSafeArea(edges: .bottom)
        }
        .haptic(.selection, trigger: picked, enabled: settings.haptics)
    }
}
