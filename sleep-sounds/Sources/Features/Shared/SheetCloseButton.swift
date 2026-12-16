import SwiftUI

/// The small x in a soft circle at the top right of a sheet, as on the reference's sheets.
struct SheetCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button("Close", systemImage: "xmark", action: action)
            .labelStyle(.iconOnly)
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
            .frame(width: 32, height: 32)
            .background(Theme.veil, in: .circle)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .contentShape(.rect)
            .buttonStyle(PressStyle())
    }
}
