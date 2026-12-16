import SwiftUI

/// The first-sip screen's frame: a heading, the empty (or filling) character, and a slot at the
/// bottom for the drink. The units step shows it dimmed behind its card, so the two line up.
struct FirstSipStage<Header: View, Bottom: View>: View {
    let critter: Critter
    var bands: [IntakeBand] = []
    var goalMl = 2000
    var isComplete = false
    var ripples = false
    @ViewBuilder let header: Header
    @ViewBuilder let bottom: Bottom

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            header
                .frame(minHeight: Theme.Size.stepHeader)
                .padding(.top, Theme.Spacing.section + Theme.Spacing.xs)
                .padding(.horizontal, Theme.Spacing.section)
            CritterFill(critter: critter, bands: bands, goalMl: goalMl, isComplete: isComplete, ripples: ripples)
                .frame(maxWidth: Theme.Size.onboardingCharacter, maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.section)
            bottom
                .frame(height: Theme.Size.firstSipSlot)
                .padding(.bottom, Theme.Spacing.md)
        }
        .frame(maxWidth: .infinity)
    }
}

extension FirstSipStage where Header == FirstSipTitle, Bottom == Color {
    /// The stage as the units step shows it: the heading and the empty character.
    init(critter: Critter) {
        self.init(critter: critter) { FirstSipTitle() } bottom: { Color.clear }
    }
}
