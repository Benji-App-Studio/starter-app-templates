import SwiftUI

/// A colour look: its accent and wash as a small preview, its name, and whether it is active,
/// owned or how many leaves it costs.
struct LookCard: View {
    let look: Palette
    let isActive: Bool
    let isOwned: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .fill(Theme.accentSoft.color(in: look))
                    VStack(spacing: Theme.Spacing.xs) {
                        Circle().fill(Theme.accent.color(in: look))
                            .frame(width: Theme.Spacing.section, height: Theme.Spacing.section)
                        Capsule().fill(Theme.accent.color(in: look))
                            .frame(width: Theme.Size.swatch, height: Theme.Spacing.xs)
                    }
                }
                .frame(height: Theme.Size.badge + Theme.Spacing.md)
                Text(look.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Group {
                    if isActive {
                        Label("Active", systemImage: "checkmark.circle.fill").foregroundStyle(Theme.forest)
                    } else if isOwned {
                        Text("Use").foregroundStyle(Theme.accent)
                    } else {
                        LeafLabel(count: look.price)
                    }
                }
                .font(Theme.Typeface.label)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isActive ? Theme.accent : Theme.hairline,
                                  lineWidth: isActive ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isActive)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(look.title) look, \(isActive ? "active" : isOwned ? "owned" : "\(look.price) leaves")")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
