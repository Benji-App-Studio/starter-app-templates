import SwiftUI

/// A step's title and line, then the heavy label rule drawing across once from the left.
struct StepHeading: View {
    let title: String
    let message: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Text(message)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            LabelRule(weight: Theme.Rule.heavy, drawn: drawn || reduceMotion)
                .padding(.top, Theme.Spacing.xxs)
        }
        .onAppear {
            withAnimation(Motion.rule) { drawn = true }
        }
    }
}
