import SwiftUI

/// A feed that mixes breast and bottle: switch between the two halves of the same session.
struct ComboForm: View {
    @Bindable var draft: LogDraft
    let previousSide: Side?
    let lastAmountML: Double?
    let timerChanged: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SegmentedPicker(options: [("breastfeed", "Breastfeed"), ("bottle", "Bottle")], selection: $draft.comboMode)
            ZStack(alignment: .top) {
                if draft.subtype == "bottle" {
                    BottleForm(draft: draft, lastAmountML: lastAmountML)
                        .transition(TimeSlide(forward: true))
                } else {
                    BreastfeedForm(draft: draft, previousSide: previousSide, timerChanged: timerChanged)
                        .transition(TimeSlide(forward: false))
                }
            }
            .animation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion), value: draft.subtype)
        }
    }
}
