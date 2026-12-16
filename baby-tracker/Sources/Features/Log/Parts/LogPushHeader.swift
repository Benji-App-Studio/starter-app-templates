import SwiftUI

/// The tinted bar of a list pushed inside a log sheet (foods, medicines): back on the left, the title.
struct LogPushHeader: View {
    let title: String
    let tint: Color
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.light))
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Back")
            Spacer()
            Text(title)
                .font(Theme.Typeface.sheetTitle)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Color.clear.frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(tint)
    }
}
