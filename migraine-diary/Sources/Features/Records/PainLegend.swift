import SwiftUI

/// The pain colour ramp with its ends named, and the neutral mark for an attack with no pain
/// logged, under the calendar.
struct PainLegend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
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
            HStack(spacing: Theme.Spacing.xs) {
                Circle()
                    .fill(Theme.painUnlogged)
                    .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                Text("Attack, pain not logged")
            }
        }
        .font(Theme.Typeface.small)
        .foregroundStyle(Theme.muted)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Days are coloured by highest pain, from green for mild to red for severe. Grey means an attack with no pain logged.")
    }
}
