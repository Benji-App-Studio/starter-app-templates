import SwiftData
import SwiftUI

/// "Finish book": a rating in half stars and the day it was finished.
struct FinishBookSheet: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var rating: Double = 0
    @State private var date = Date.now
    @State private var finishes = 0

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Finish book", symbol: "checkmark.seal.fill") { dismiss() }
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    BookCover(book: book, width: Theme.Size.rowCoverWidth * 1.5)
                    Text(book.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    StarRating(rating: rating, size: .title) { rating = $0 }
                    Text("Tap a star twice to get a half-star")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    DatePicker("Finished on", selection: $date, in: ...Date.now, displayedComponents: .date)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Finish") {
                SessionActions.finish(book, rating: rating, date: date, context: context, model: model)
                finishes += 1
                dismiss()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.surface)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: rating)
        .sensoryFeedback(.success, trigger: finishes)
        .onAppear { rating = book.rating }
    }
}
