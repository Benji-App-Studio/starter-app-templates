import SwiftData
import SwiftUI

/// "Add reading session": pages from and to, how long, and the day, for reading done away from
/// the timer.
struct ManualSessionSheet: View {
    let book: Book
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var fromPage = ""
    @State private var toPage = ""
    @State private var hours = 0
    @State private var minutes = 30
    @State private var date = Date.now

    private var from: Int? { Int(fromPage) }
    private var to: Int? { Int(toPage) }

    private var problem: String? {
        guard let from, let to else { return nil }
        if to < from { return "The last page comes before the first." }
        if to > book.pageCount { return "This book has \(book.pageCount) pages." }
        return nil
    }

    private var isValid: Bool {
        from != nil && to != nil && problem == nil && hours * 60 + minutes > 0
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Add reading session", symbol: "clock.badge.checkmark") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        FormField(title: "From page", text: $fromPage, keyboard: .numberPad)
                        FormField(title: "To page", text: $toPage, keyboard: .numberPad)
                    }
                    if let problem {
                        Label(problem, systemImage: "exclamationmark.circle")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.danger)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        SectionLabel(title: "Read time")
                        HStack(spacing: 0) {
                            Picker("Hours", selection: $hours) {
                                ForEach(0..<13, id: \.self) { Text("\($0) h").tag($0) }
                            }
                            Picker("Minutes", selection: $minutes) {
                                ForEach(0..<60, id: \.self) { Text("\($0) min").tag($0) }
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: Theme.Size.smallArt)
                    }
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Add Session", isEnabled: isValid, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: hours)
        .sensoryFeedback(.selection, trigger: minutes)
        .onAppear { fromPage = String(book.currentPage) }
    }

    private func save() {
        guard isValid, let from, let to else { return }
        let outcome = SessionActions.log(
            book: book, seconds: (hours * 60 + minutes) * 60, startPage: from, endPage: to, date: date,
            context: context, model: model
        )
        router.pendingWrapUp = outcome
        dismiss()
    }
}
