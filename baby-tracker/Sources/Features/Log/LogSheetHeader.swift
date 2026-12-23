import SwiftUI

/// The tinted bar on every log sheet: close on the left, the title in serif, Save on the right.
struct LogSheetHeader: View {
    let title: String
    let tint: Color
    let saveTitle: String
    let canSave: Bool
    let close: () -> Void
    let save: () -> Void

    var body: some View {
        HStack {
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.title3.weight(.light))
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Close")
            Spacer()
            Text(title)
                .font(Theme.Typeface.sheetTitle)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: save) {
                Text(saveTitle)
                    .font(.body.weight(.medium))
                    .frame(minWidth: Theme.Size.minTap, minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .disabled(!canSave)
            .opacity(canSave ? 1 : 0.4)
            .animation(Motion.quick, value: canSave)
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(tint)
    }
}
