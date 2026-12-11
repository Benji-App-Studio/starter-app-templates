import SwiftUI

/// A row with a round or square check on the left: formats, progress units, the two status boxes.
struct CheckRow: View {
    let title: String
    let isOn: Bool
    var isSquare = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                CheckMark(isOn: isOn, isSquare: isSquare)
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
