import SwiftUI

/// The six paper colours as swatches. The chosen one gets a ring.
struct PaperPicker: View {
    @Binding var selection: Int
    private let names = ["Butter", "Mint", "Blush", "Sky", "Lilac", "Peach"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Theme.Pastel.all.indices, id: \.self) { index in
                Button { selection = index } label: {
                    Circle()
                        .fill(Theme.Pastel.at(index))
                        .overlay { Circle().strokeBorder(Theme.hairline) }
                        .padding(selection == index ? 4 : 6)
                        .overlay {
                            Circle().strokeBorder(selection == index ? Theme.ink : .clear, lineWidth: 2)
                        }
                        .frame(width: 34, height: 34)
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.9))
                .animation(Motion.quick, value: selection)
                .accessibilityLabel("\(names[index]) paper")
                .accessibilityAddTraits(selection == index ? .isSelected : [])
            }
        }
    }
}
