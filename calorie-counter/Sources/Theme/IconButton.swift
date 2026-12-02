import SwiftUI

/// An icon-only button with a full 44 pt hit area. The title is read by VoiceOver.
struct IconButton: View {
    let title: String
    let systemImage: String
    var font: Font = Theme.Typeface.headline.weight(.heavy)
    var color: Color = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(font)
                .foregroundStyle(color)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .buttonStyle(RowPressStyle())
    }
}
