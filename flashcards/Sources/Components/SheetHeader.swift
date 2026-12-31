import SwiftUI

/// The top of a custom sheet: a centered title and a round close button on the right.
struct SheetHeader: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, Theme.Size.tap)
            HStack {
                Spacer()
                Button { onClose() } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: 30, height: 30)
                        .background(Theme.field, in: .circle)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
        }
        .frame(minHeight: Theme.Size.tap)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
