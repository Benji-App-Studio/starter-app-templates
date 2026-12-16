import SwiftUI

/// One character in the collection, on a pale portrait tile: in colour when collected, with a
/// big check over it when active; a faint silhouette when not.
struct CritterCell: View {
    let critter: Critter
    let collected: Bool
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.cell)
                    .fill(Theme.accentWash.opacity(0.6))
                Group {
                    if collected {
                        Image(decorative: critter.imageName).resizable().scaledToFit()
                    } else {
                        Image(decorative: critter.imageName).resizable().renderingMode(.template).scaledToFit()
                            .foregroundStyle(Theme.silhouette)
                    }
                }
                .padding(.horizontal, Theme.Spacing.xxs)
                .padding(.vertical, Theme.Spacing.xs)
            }
            .aspectRatio(Theme.Size.cellAspect, contentMode: .fit)
            .overlay {
                if active {
                    Image(systemName: "checkmark")
                        .font(Theme.Typeface.headline.weight(.heavy))
                        .foregroundStyle(.white)
                        .frame(width: Theme.Size.activeCheck, height: Theme.Size.activeCheck)
                        .background(Theme.accent, in: .circle)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(PressStyle())
        .disabled(!collected)
        .animation(Motion.quick, value: active)
        .accessibilityLabel(collected ? critter.name : "Not collected yet")
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}
