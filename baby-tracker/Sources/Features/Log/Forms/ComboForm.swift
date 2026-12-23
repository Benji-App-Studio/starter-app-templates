import SwiftUI

/// A feed that mixes breast and bottle: switch between the two halves of the same session.
struct ComboForm: View {
    @Bindable var draft: LogDraft
    let previousSide: Side?
    let lastAmountML: Double?
    let timerChanged: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: -1) {
            FormGroup {
                LogSegmented(options: [("breastfeed", "Breastfeed"), ("bottle", "Bottle Feed")], selection: $draft.comboMode)
                    .padding(.horizontal, -Theme.Spacing.xs)
                    .ledgerSection(vertical: Theme.Spacing.xs)
            }
            Group {
                if draft.subtype == "bottle" {
                    BottleForm(draft: draft, lastAmountML: lastAmountML)
                } else {
                    BreastfeedForm(draft: draft, previousSide: previousSide, timerChanged: timerChanged)
                }
            }
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            .id(draft.subtype)
        }
        .animation(Motion.step, value: draft.subtype)
    }
}
