import SwiftUI

/// One brush in the brush sheet: its sample stroke, its name, and a lock when it needs the subscription.
struct BrushTile: View {
    let kind: BrushKind
    let paint: Paint
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                BrushPreview(kind: kind, paint: paint)
                    .frame(height: 56)
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(kind.title)
                        .font(Theme.Typeface.callout.weight(isSelected ? .semibold : .regular))
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
            }
            .padding(Theme.Spacing.xs)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: 2)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel(isLocked ? "\(kind.title), locked" : kind.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
