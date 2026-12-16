import SwiftUI

/// "Book end date": the day the reader wants to finish this book by.
struct EndGoalSheet: View {
    let book: Book
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var saves = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Book end date", symbol: "flag.checkered") { dismiss() }
            Text("Enter the date by which you want to finish this book!")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.gutter)
            DatePicker("End date", selection: $date, in: Date.now..., displayedComponents: .date)
                .datePickerStyle(.graphical)
                .padding(.horizontal, Theme.Spacing.sm)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Save") {
                    book.endGoal = date
                    saves += 1
                    dismiss()
                }
                if book.endGoal != nil {
                    LinkButton(title: "Remove end date", ink: Theme.danger) {
                        book.endGoal = nil
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear { date = book.endGoal ?? Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now }
    }
}
