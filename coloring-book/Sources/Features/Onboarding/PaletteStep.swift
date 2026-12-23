import SwiftUI

/// "Which are your favorite color palettes?": a card per palette, pick any.
struct PaletteStep: View {
    @Binding var picked: Set<String>

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(OnboardingConfig.paletteOptions, id: \.self) { id in
                if let palette = PaletteConfig.palette(id: id) {
                    let isOn = picked.contains(id)
                    SelectableCard(isSelected: isOn, label: palette.name) {
                        picked.formSymmetricDifference([id])
                    } content: {
                        VStack(spacing: Theme.Spacing.xs) {
                            HStack(spacing: Theme.Spacing.xs) {
                                ForEach(palette.paints.prefix(4)) { SwatchDot(paint: $0, size: 28) }
                            }
                            HStack(spacing: Theme.Spacing.xs) {
                                ForEach(palette.paints.dropFirst(4)) { SwatchDot(paint: $0, size: 28) }
                            }
                            Text(palette.name)
                                .font(Theme.Typeface.body.weight(isOn ? .bold : .regular))
                                .foregroundStyle(isOn ? Theme.accent : Theme.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.md)
                    }
                }
            }
        }
    }
}
