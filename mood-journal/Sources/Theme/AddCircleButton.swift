import SwiftUI

/// The quiet round "+" that sits at the trailing edge of a mood-card block.
struct AddCircleButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(.title3, weight: .medium))
                .dynamicTypeSize(...Theme.Size.circleSymbolType)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.addCircle, height: Theme.Size.addCircle)
                .background(Theme.fill.shadow(Theme.Shadow.control), in: .circle)
                .overlay(Circle().stroke(Theme.card, lineWidth: 2))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
