import SwiftUI

/// The seven colors; the chosen one wears a ring.
struct ColorDots: View {
    @Binding var selection: TaskColor

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TaskColor.allCases) { color in
                Button {
                    selection = color
                } label: {
                    Circle()
                        .fill(color.color)
                        .frame(width: 30, height: 30)
                        .padding(4)
                        .overlay {
                            Circle()
                                .strokeBorder(color.color, lineWidth: 2)
                                .opacity(selection == color ? 1 : 0)
                                .scaleEffect(selection == color ? 1 : 0.8)
                        }
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.9))
                .accessibilityLabel(color.name)
                .accessibilityAddTraits(selection == color ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
