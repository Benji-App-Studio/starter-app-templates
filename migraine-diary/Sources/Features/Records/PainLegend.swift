import SwiftUI

/// The pain colour ramp with its ends named, under the calendar.
struct PainLegend: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text("Mild")
            HStack(spacing: Theme.Spacing.hair) {
                ForEach(0...10, id: \.self) { level in
                    Rectangle().fill(Theme.pain(level))
                }
            }
            .frame(height: Theme.Size.dot)
            .clipShape(.capsule)
            Text("Severe")
        }
        .font(Theme.Typeface.small)
        .foregroundStyle(Theme.muted)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Days are coloured by highest pain, from green for mild to red for severe")
    }
}
