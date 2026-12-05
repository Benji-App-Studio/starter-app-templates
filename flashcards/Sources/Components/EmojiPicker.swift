import SwiftUI

/// A fixed grid of emoji for deck and folder icons.
struct EmojiPicker: View {
    @Binding var selection: String

    static let options = ["📘", "📗", "📕", "📙", "🧠", "🌍", "🗣️", "✏️", "🎓", "🔬", "⚗️", "🧬",
                          "💊", "🩺", "🎵", "🎨", "💻", "📈", "⚖️", "🏛️", "🍳", "✈️", "⭐️", "🌱"]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 6),
                  spacing: Theme.Spacing.xs) {
            ForEach(Self.options, id: \.self) { emoji in
                let isSelected = emoji == selection
                Button {
                    selection = emoji
                } label: {
                    Text(emoji)
                        .font(.title2)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
                        }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(emoji)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selection)
        .haptic(.selection, trigger: selection)
    }
}
