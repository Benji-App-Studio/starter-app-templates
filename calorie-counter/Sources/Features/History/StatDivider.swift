import SwiftUI

/// The rule between two cells of the stat box: upright while the cells sit in a row, flat once they
/// stack at accessibility text sizes.
struct StatDivider: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            LabelRule(color: Theme.ink)
        } else {
            Rectangle()
                .fill(Theme.ink)
                .frame(width: Theme.Rule.hair)
                .frame(maxHeight: .infinity)
                .accessibilityHidden(true)
        }
    }
}
