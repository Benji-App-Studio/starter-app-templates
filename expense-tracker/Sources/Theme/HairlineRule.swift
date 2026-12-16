import SwiftUI

/// The solid hairline between form and settings rows. Lists of money keep the dashed rule.
struct HairlineRule: View {
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1 / displayScale)
            .accessibilityHidden(true)
    }
}
