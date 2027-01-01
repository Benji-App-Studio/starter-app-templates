import SwiftUI

/// One finished print, large, with what it stands for.
struct PrintPage: View {
    let print: FinishedSheet

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                PrintView(sheet: print.sheet, days: Double(PrintSheet.length))
                    .padding(Theme.Size.margin)
                    .sheetOfPaper()
                    .frame(maxWidth: Theme.Size.bigSheet)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(print.habitName)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Print \(print.number), finished \(print.day.start.formatted(.dateTime.month(.wide).day().year()))")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                SharePrintLink(print: print)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}
