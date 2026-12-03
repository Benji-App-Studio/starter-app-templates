import SwiftUI

/// A dashed hairline rule between rows.
struct DashedRule: View {
    var axis: Axis = .horizontal

    var body: some View {
        DashedLine(axis: axis)
            .stroke(Theme.rule, style: Theme.Stroke.dash)
            .frame(width: axis == .vertical ? 1 : nil, height: axis == .horizontal ? 1 : nil)
            .accessibilityHidden(true)
    }
}
