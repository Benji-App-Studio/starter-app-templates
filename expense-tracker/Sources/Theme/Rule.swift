import SwiftUI

/// A ledger rule: the hairline that separates rows. `double` is the rule under a total.
struct Rule: View {
    var double = false

    var body: some View {
        VStack(spacing: Theme.Spacing.hairline) {
            Rectangle().fill(Theme.rule).frame(height: Theme.Stroke.rule)
            if double {
                Rectangle().fill(Theme.rule).frame(height: Theme.Stroke.rule)
            }
        }
        .accessibilityHidden(true)
    }
}
