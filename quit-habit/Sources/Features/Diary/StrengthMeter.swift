import SwiftUI

/// Craving strength as five dots, before and after: the drop is the point of the entry.
struct StrengthMeter: View {
    let before: Int
    let after: Int?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text("Strength")
                .font(Theme.Typeface.quiet)
                .foregroundStyle(Theme.secondary)
            dots(before, tint: Theme.coral)
            if let after {
                Image(systemName: "arrow.right")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Theme.muted)
                dots(after, tint: Theme.mint)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private func dots(_ value: Int, tint: Color) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(Strength.range, id: \.self) { step in
                Circle()
                    .fill(step <= value ? tint : Theme.sunken)
                    .frame(width: Theme.Size.strengthDot, height: Theme.Size.strengthDot)
            }
        }
    }

    private var label: String {
        if let after {
            "Strength went from \(Strength.title(before).lowercased()) to \(Strength.title(after).lowercased())"
        } else {
            "Strength: \(Strength.title(before).lowercased())"
        }
    }
}
