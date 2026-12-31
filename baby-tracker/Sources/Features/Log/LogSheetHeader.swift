import SwiftUI

/// The top of every log sheet: close on the left, the title in serif, Save on the right.
struct LogSheetHeader: View {
    let title: String
    let saveTitle: String
    let canSave: Bool
    let close: () -> Void
    let save: () -> Void

    var body: some View {
        SheetHeader(title: title, symbol: "xmark", label: "Close", action: close) {
            Button(action: save) {
                Text(saveTitle)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(canSave ? Theme.onAccent : Theme.muted)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.headerButton)
                    .background(canSave ? Theme.accent : Theme.raised, in: .capsule)
                    .frame(minHeight: Theme.Size.minTap)
                    .contentShape(.capsule)
            }
            .buttonStyle(PressStyle())
            .disabled(!canSave)
            .animation(Motion.quick, value: canSave)
        }
    }
}
