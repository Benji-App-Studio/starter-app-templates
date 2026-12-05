import SwiftUI

/// The page before the camera: Mira's face with a line sweeping down it, and what the photo is for.
struct PhotoIntroStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle) {
            ArtImage(name: Art.miraFront)
                .frame(width: Theme.Size.heroArt, height: Theme.Size.heroArt)
                .background { Circle().fill(Tint.sky.color).padding(Theme.Spacing.md) }
                .overlay {
                    if !reduceMotion {
                        PhaseAnimator([0.2, 0.8]) { level in
                            GeometryReader { proxy in
                                Capsule()
                                    .fill(Theme.accent)
                                    .frame(width: proxy.size.width * 0.7, height: 3)
                                    .position(x: proxy.size.width / 2, y: proxy.size.height * level)
                            }
                        } animation: { _ in
                            .easeInOut(duration: Motion.breath)
                        }
                    }
                }
                .accessibilityHidden(true)
                .padding(.top, Theme.Spacing.md)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }
}
