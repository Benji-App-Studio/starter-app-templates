import SwiftUI

/// The eight inks.
struct EditorInks: View {
    @Binding var selection: HabitColor

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HabitColor.allCases) { color in
                Button { selection = color } label: {
                    Circle()
                        .fill(color.ink)
                        .padding(selection == color ? 5 : 2)
                        .overlay {
                            if selection == color { Circle().strokeBorder(Theme.ink, lineWidth: Theme.Line.selection) }
                        }
                        .frame(width: Theme.Size.swatch + 4, height: Theme.Size.swatch + 4)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(depth: 0.88))
                .accessibilityLabel(color.name)
                .accessibilityAddTraits(selection == color ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selection)
    }
}
