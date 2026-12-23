import SwiftUI

/// "Which of these premium brushes are you most excited to try?": each brush shows a stroke
/// painted by the real brush code, pick any.
struct BrushStep: View {
    @Binding var picked: Set<String>

    /// A different paint per brush, so the list reads as a set of tools rather than one color.
    private let paints: [BrushKind: UInt32] = [
        .watercolor: 0x3D6FD6, .airbrush: 0x8C4FA3, .glitter: 0xE0A21B,
        .halftone: 0xD0425A, .neon: 0x8A4DF0, .spray: 0x2A9D8F,
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(OnboardingConfig.brushOptions) { kind in
                let isOn = picked.contains(kind.rawValue)
                SelectableCard(isSelected: isOn, label: kind.title) {
                    picked.formSymmetricDifference([kind.rawValue])
                } content: {
                    VStack(spacing: Theme.Spacing.xs) {
                        BrushPreview(kind: kind, paint: Paint(hex: paints[kind] ?? 0xE4572E))
                            .frame(height: 76)
                            .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                        Text(kind.title)
                            .font(Theme.Typeface.body.weight(isOn ? .bold : .regular))
                            .foregroundStyle(isOn ? Theme.accent : Theme.secondary)
                    }
                    .padding(Theme.Spacing.xs)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}
