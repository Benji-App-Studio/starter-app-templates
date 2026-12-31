import PhotosUI
import SwiftUI

/// The line over the grid: the count, importing a photo, and Select.
struct RollBar: View {
    let count: Int
    let isSelecting: Bool
    @Binding var pickerItem: PhotosPickerItem?
    let onSelect: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(count == 1 ? "1 print" : "\(count) prints")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(count)))
                .frame(maxWidth: .infinity, alignment: .leading)
            if !isSelecting {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "plus")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 36, height: 36)
                        .background(Theme.surface, in: .circle)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Edit a photo")
            }
            Button(action: onSelect) {
                Text(isSelecting ? "Done" : "Select")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .lineLimit(1)
                    .foregroundStyle(isSelecting ? Theme.background : Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 36)
                    .background(isSelecting ? Theme.ink : Theme.surface, in: .capsule)
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
