import SwiftUI

/// The look of a header button, shared by plain buttons and the "…" menu.
struct HeaderIconLabel: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .frame(width: 44, height: 28)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.field)
                    .strokeBorder(Theme.ink.opacity(0.75), lineWidth: 1)
            }
            .frame(minWidth: Theme.Size.minTap, minHeight: Theme.Size.minTap)
            .contentShape(.rect)
    }
}
