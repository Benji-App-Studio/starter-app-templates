import SwiftUI

/// A symptom with its icon and four stars for how strong it is.
struct SymptomRow: View {
    let symptom: Symptom
    let level: Int
    let onLevel: (Int) -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symptom.symbol)
                .font(.body)
                .foregroundStyle(level > 0 ? Theme.accent : Theme.muted)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(level > 0 ? Theme.accentSoft : Theme.well, in: .circle)
                .accessibilityHidden(true)
            Text(symptom.title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            StarRating(level: level, onLevel: onLevel)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(symptom.title)
    }
}
