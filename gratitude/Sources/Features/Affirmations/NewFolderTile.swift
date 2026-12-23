import SwiftUI

/// The first tile in "For You": makes a new folder.
struct NewFolderTile: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 48, height: 48)
                    .background(Theme.accentSoft, in: .circle)
                Text("New folder")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .dynamicTypeSize(...DynamicTypeSize.large)
            .frame(width: Theme.Size.deckCard.width, height: Theme.Size.deckCard.height)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.accent.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }
}
