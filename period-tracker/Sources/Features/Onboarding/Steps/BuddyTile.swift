import SwiftUI

struct BuddyTile: View {
    let buddy: Buddy
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Group {
                    if let pose = buddy.pose {
                        Mascot(pose: pose, size: Theme.Size.buddy)
                    } else {
                        Image(systemName: "nosign")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.muted)
                            .frame(width: Theme.Size.buddy, height: Theme.Size.buddy)
                    }
                }
                Text(buddy.title)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
            }
            .padding(Theme.Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .overlay(alignment: .topTrailing) {
                CheckMark(isOn: isSelected).padding(Theme.Spacing.xs)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
