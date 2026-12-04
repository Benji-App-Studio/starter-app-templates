import SwiftUI

/// One character in the collection: in colour when collected (check when active), a pale
/// silhouette when not.
struct CritterCell: View {
    let critter: Critter
    let collected: Bool
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .fill(Theme.accentWash)
                Group {
                    if collected {
                        Image(critter.imageName).resizable().scaledToFit()
                    } else {
                        Image(critter.imageName).resizable().renderingMode(.template).scaledToFit()
                            .foregroundStyle(Theme.silhouette)
                    }
                }
                .padding(Theme.Spacing.xs)
            }
            .aspectRatio(1, contentMode: .fit)
            .overlay(alignment: .bottomTrailing) {
                if active {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(Theme.accent, in: .circle)
                        .padding(Theme.Spacing.xxs)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(Theme.accent, lineWidth: active ? Theme.Stroke.selected : 0)
            }
        }
        .buttonStyle(PressStyle())
        .disabled(!collected)
        .animation(Motion.quick, value: active)
        .accessibilityLabel(collected ? critter.name : "Not collected yet")
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}
