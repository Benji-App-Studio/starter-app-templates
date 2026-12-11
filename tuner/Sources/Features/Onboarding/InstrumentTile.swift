import SwiftUI

/// A headstock tile in "What instrument are you tuning?". The picked one gets a cyan border and a
/// check, like the reference's green one.
struct InstrumentTile: View {
    let instrument: Instrument
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(instrument.headstock)
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.instrumentTile * 0.72)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                Text(instrument.name)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.instrumentTile)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .stroke(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .topTrailing) {
                CheckMark(isOn: isSelected)
                    .padding(Theme.Spacing.xs)
                    .opacity(isSelected ? 1 : 0)
            }
            .neonGlow(Theme.accent, radius: Theme.glowRadius / 2, isOn: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(instrument.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("onboarding-\(instrument.id)")
    }
}
