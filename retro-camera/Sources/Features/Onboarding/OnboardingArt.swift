import SwiftUI

/// The composed picture for the steps that have one, drawn at a fixed size and fitted into the
/// space above the text.
struct OnboardingArt: View {
    let step: OnboardingStep
    let isTried: Bool
    let isPeeking: Bool

    var body: some View {
        // Pictures only: the title and line under them say what each step shows.
        Group { art }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var art: some View {
        switch step {
        case .films:
            FittedArt(size: CGSize(width: 340, height: 430)) { FilmSpread() }
        case .cameras:
            FittedArt(size: CGSize(width: 300, height: 440)) { ViewfinderCard() }
        case .collage:
            FittedArt(size: CGSize(width: 330, height: 430)) { CollageBoard() }
        case .tryFrame:
            FittedArt(size: CGSize(width: 300, height: 380)) { PicnicPrint(isOut: isTried && !isPeeking) }
        case .simple, .tryFilm, .tryPocket:
            Color.clear
        }
    }
}
