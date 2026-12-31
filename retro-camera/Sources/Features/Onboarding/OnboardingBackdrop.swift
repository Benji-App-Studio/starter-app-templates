import SwiftUI

/// What sits behind an onboarding step, edge to edge: a scene photo developed in a film, or the
/// darkroom with composed art on it. The try steps develop the photo in place when tried.
struct OnboardingBackdrop: View {
    let step: OnboardingStep
    let isTried: Bool
    /// True while the person holds the photo to see it before the film.
    let isPeeking: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var showsAfter: Bool { isTried && !isPeeking }

    var body: some View {
        ZStack {
            Theme.Darkroom.background
            if let scene = step.scene {
                if step.tryLabel != nil && step != .tryFrame {
                    FilterSlide(progress: showsAfter ? 1 : 0) {
                        ScenePhoto(name: scene, recipe: step.sceneRecipe)
                    } after: {
                        ScenePhoto(name: scene, recipe: step.triedRecipe)
                    }
                } else {
                    ScenePhoto(name: scene, recipe: step.sceneRecipe)
                }
                if step == .tryFrame {
                    // Once tried, the print sits alone on the darkroom table.
                    Theme.Darkroom.background.opacity(showsAfter ? 0.82 : 0)
                }
                if step == .cameras {
                    // The viewfinder card is the subject; the street stays behind it, dimmed.
                    Color.black.opacity(0.45)
                }
            }
            // Keeps the white title and line readable on any photo.
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.32),
                    .init(color: .black.opacity(0.62), location: 0.6),
                    .init(color: .black.opacity(0.92), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
        .animation(Motion.reduced(isPeeking ? Motion.filterQuick : Motion.filter, reduceMotion: reduceMotion), value: showsAfter)
    }
}
