import SwiftUI

/// A number pad with delete, for the passcode screens.
struct KeypadView: View {
    let type: (String) -> Void
    let delete: () -> Void

    private let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["", "0", "⌫"]]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: Theme.Spacing.lg) {
                    ForEach(row, id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(width: Theme.Size.keypadKey, height: Theme.Size.keypadKey)
                        } else {
                            Button { key == "⌫" ? delete() : type(key) } label: {
                                Group {
                                    if key == "⌫" {
                                        Image(systemName: "delete.left")
                                    } else {
                                        Text(key)
                                    }
                                }
                                .font(.system(.title, design: .rounded, weight: .medium))
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.keypadKey, height: Theme.Size.keypadKey)
                                .background(key == "⌫" ? .clear : Theme.card, in: .circle)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(key == "⌫" ? "Delete" : key)
                        }
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
