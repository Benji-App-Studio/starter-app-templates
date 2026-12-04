import SwiftUI

/// A plan to pick: a title, its price line and a ring that fills when chosen.
struct PlanCard: View {
    let title: String
    let price: String
    var compareAt: String?
    var badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: Theme.Spacing.xs) {
                        if let compareAt {
                            Text(compareAt)
                                .strikethrough()
                                .foregroundStyle(Theme.secondary)
                        }
                        Text(price)
                            .foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.subheadline)
                }
                Spacer(minLength: Theme.Spacing.xs)
                if let badge {
                    Text(badge)
                        .font(Theme.Typeface.tinyLabel)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.coral, in: .capsule)
                }
                ZStack {
                    Circle().strokeBorder(isSelected ? Theme.accent : Theme.muted, lineWidth: Theme.Stroke.selected)
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Theme.accent, in: .circle)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 24, height: 24)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 68)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
