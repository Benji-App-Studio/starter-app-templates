import SwiftUI

/// A row of avatar colors.
struct TintPicker: View {
    @Binding var selection: AvatarTint

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(AvatarTint.allCases) { tint in
                Button {
                    selection = tint
                } label: {
                    Circle()
                        .fill(tint.color)
                        .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                        .overlay {
                            Circle()
                                .strokeBorder(Theme.ink, lineWidth: selection == tint ? 3 : 0)
                                .padding(-5)
                        }
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(tint.name)
                .accessibilityAddTraits(selection == tint ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
