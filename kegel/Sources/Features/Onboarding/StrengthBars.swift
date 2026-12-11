import SwiftUI

/// Three segments that light up to show pelvic floor strength: 1 low, 3 high.
struct StrengthBars: View {
    let filled: Int
    let tint: Color
    let label: String
    var drawn = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Strength")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.onStage.opacity(0.7))
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<3, id: \.self) { index in
                    Capsule()
                        .fill(drawn && index < filled ? tint : Theme.onStage.opacity(0.15))
                        .frame(height: Theme.Size.progressBar)
                }
            }
            Text(label)
                .font(Theme.Typeface.headline)
                .foregroundStyle(tint)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Strength \(label)")
    }
}
