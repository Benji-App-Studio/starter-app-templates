import SwiftUI

/// The hairline between trial columns: upright beside them, flat between them once they stack.
struct TrialDivider: View {
    let isStacked: Bool

    var body: some View {
        if isStacked {
            LabelRule(color: Theme.hairline)
        } else {
            Rectangle()
                .fill(Theme.hairline)
                .frame(width: Theme.Rule.hair)
                .accessibilityHidden(true)
        }
    }
}
