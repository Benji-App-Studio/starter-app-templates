import SwiftUI

/// The big bread-board sign that starts things: FOCUS!, START.
struct FocusBoardButton: View {
    let title: String
    var width: CGFloat = Theme.Size.focusBoard
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(decorative: "ui-board")
                .resizable()
                .scaledToFit()
                .frame(width: width)
                .overlay {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, width * 0.12)
                        .offset(y: width * 0.05)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title.capitalized)
    }
}
