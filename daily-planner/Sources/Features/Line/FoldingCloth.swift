import SwiftUI

/// The cloth under the words. `fold` runs from 0 (hangs open) to 2 (a bundle). A long cloth folds
/// twice, a short one once.
struct FoldingCloth: View, Animatable {
    let color: TaskColor
    /// Height when it hangs open, and as a bundle.
    let open: CGFloat
    let bundle: CGFloat
    var fold: CGFloat
    var sag: CGFloat
    var wind: CGFloat

    var animatableData: AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>> {
        get { .init(fold, .init(sag, wind)) }
        set { fold = newValue.first; sag = newValue.second.first; wind = newValue.second.second }
    }

    var body: some View {
        let state = FoldState(fold: fold, open: open, bundle: bundle)
        ZStack(alignment: .top) {
            Cloth(color: color, shape: ClothShape(left: sag * 0.18, middle: sag, wind: wind * (1 - min(fold * 2, 1))))
                .frame(height: max(state.hanging, 1))
            if state.flap > 1 {
                back.frame(height: state.flap)
                    .offset(y: state.hanging - state.flap)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// The back of the cloth over the front. Its lower edge is the fold, with the layers under it.
    private var back: some View {
        ZStack(alignment: .bottom) {
            ForEach([4.0, 2.0, 0.0], id: \.self) { layer in
                UnevenRoundedRectangle(topLeadingRadius: 2, bottomLeadingRadius: 9, bottomTrailingRadius: 9, topTrailingRadius: 2)
                    .fill(color.cloth.mix(with: color.thread, by: layer == 0 ? 0.16 : 0.5))
                    .padding(.horizontal, layer * 0.8)
                    .offset(y: layer)
            }
            Rectangle()
                .fill(color.thread)
                .frame(height: 3)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .shadow(color: Theme.clothShadow, radius: 4, y: 2)
    }
}

/// How much hangs down and how much is folded up at a moment of the fold.
struct FoldState {
    let hanging: CGFloat
    let flap: CGFloat

    init(fold: CGFloat, open: CGFloat, bundle: CGFloat) {
        guard fold > 0 else { hanging = open; flap = 0; return }
        let twice = open / 2 > bundle * 1.1
        // What stays up, what turns over, and how far it has turned.
        let (stays, turns, part): (CGFloat, CGFloat, CGFloat)
        if twice {
            (stays, turns, part) = fold <= 1 ? (open / 2, open / 2, fold) : (bundle, open / 2 - bundle, fold - 1)
        } else {
            (stays, turns, part) = (bundle, open - bundle, fold / 2)
        }
        let reach = turns * cos(.pi * min(part, 1))
        hanging = stays + max(reach, 0)
        // At the end the back is pulled straight over the whole bundle.
        let covered = twice && fold > 1 ? stays : 0
        let last = min(max((fold - 1.55) / 0.45, 0), 1)
        flap = max(max(-reach, covered), last * bundle)
    }
}

/// Gives the row the height of the cloth while it folds, so what is below moves up with it.
struct FoldHeight: ViewModifier, Animatable {
    var fold: CGFloat
    let open: CGFloat
    let bundle: CGFloat

    var animatableData: CGFloat {
        get { fold }
        set { fold = newValue }
    }

    func body(content: Content) -> some View {
        let known = open > 0 && bundle > 0
        content.frame(height: known ? FoldState(fold: fold, open: open, bundle: bundle).hanging : nil, alignment: .top)
    }
}
