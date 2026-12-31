import SwiftUI

/// The border step's print: it comes down from the top blank, then develops. Tape holds it.
struct PicnicPrint: View {
    let isOut: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            SnapPrint(scene: "scene-picnic", recipe: OnboardingStep.tryFrame.triedRecipe, caption: "Saturday picnic",
                      width: 260, development: isOut ? 1 : 0)
                .rotationEffect(.degrees(-3))
                .animation(isOut ? Motion.develop.delay(0.3) : nil, value: isOut)
            Sticker(kind: .tapeCream, width: 110, angle: -6)
                .offset(y: -168)
        }
        .offset(y: isOut || reduceMotion ? 0 : -700)
        .opacity(isOut || !reduceMotion ? 1 : 0)
        .animation(Motion.reduced(Motion.eject, reduceMotion: reduceMotion), value: isOut)
    }
}
