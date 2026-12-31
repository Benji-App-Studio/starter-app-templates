import SwiftUI

/// One tall cell of the roll: opens its print, or is ticked while selecting.
struct RollCell: View {
    let item: RollItem
    let isSelecting: Bool
    let isOn: Bool
    let isNew: Bool
    let namespace: Namespace.ID
    let onDeveloped: () -> Void
    let onToggle: () -> Void
    let onSelect: () -> Void

    var body: some View {
        if isSelecting {
            Button(action: onToggle) {
                thumb
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.cell)
                            .strokeBorder(Theme.accent, lineWidth: isOn ? 3 : 0)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        SelectionMark(isOn: isOn).padding(Theme.Spacing.xs)
                    }
                    .animation(Motion.quick, value: isOn)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(item.accessibilityName)
            .accessibilityAddTraits(isOn ? .isSelected : [])
        } else {
            NavigationLink(value: item.id) {
                thumb.overlay(alignment: .topTrailing) {
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            // A badge on a fixed-size cell, so it stays small at every text size.
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                            .padding(Theme.Spacing.xs)
                    }
                }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(item.accessibilityName)
            .accessibilityValue(item.isFavorite ? "Loved" : "")
            .contextMenu {
                Button("Select", systemImage: "checkmark.circle", action: onSelect)
            }
        }
    }

    private var thumb: some View {
        // A clear tall shape sets the cell's size; the photo fills it and is cropped to it.
        Color.clear
            .aspectRatio(0.6, contentMode: .fit)
            .overlay {
                StoredImage(url: RollFiles.thumbnail(item.id), version: item.recipeData,
                            develops: isNew, onDeveloped: onDeveloped)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.cell))
            // A print with a paper border is almost the colour of the page in light mode; the
            // hairline keeps every cell the same size to the eye.
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.cell).strokeBorder(Theme.hairline) }
            .contentShape(.rect(cornerRadius: Theme.Radius.cell))
            .matchedTransitionSource(id: item.id, in: namespace) { source in
                source.clipShape(.rect(cornerRadius: Theme.Radius.cell))
            }
    }
}
