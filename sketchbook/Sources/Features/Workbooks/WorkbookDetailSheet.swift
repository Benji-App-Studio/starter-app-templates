import SwiftData
import SwiftUI

/// A workbook's cover, what's inside and the Get button.
struct WorkbookDetailSheet: View {
    let workbook: Workbook
    let owned: Journal?
    let onOpen: (Journal) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var showsPaywall = false
    @State private var confirmsGet = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                JournalCover(coverID: workbook.coverID, band: workbook.band, width: 170)
                    .padding(.top, Theme.Spacing.md)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(workbook.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text(workbook.summary)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("\(workbook.exercises.count) exercises")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ForEach(Array(workbook.exercises.enumerated()), id: \.offset) { offset, exercise in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Text("\(offset + 1)")
                                .font(Theme.Typeface.caption.weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: 24, height: 24)
                                .background(Theme.accent, in: .circle)
                            Text(exercise)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .top) {
            SheetHeader { dismiss() }
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: buttonTitle) { tapped() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .background(Theme.background)
        .confirmationDialog("Add \(workbook.title) to your shelf?", isPresented: $confirmsGet, titleVisibility: .visible) {
            Button("Get workbook") { get() }
        } message: {
            Text("It becomes a journal with one exercise per page.")
        }
        .paywallCover($showsPaywall)
        .presentationDragIndicator(.visible)
    }

    private var buttonTitle: String {
        if owned != nil { return "Open workbook" }
        return model.canGet(workbook) ? "Get" : "Unlock with Pro"
    }

    private func tapped() {
        if let owned {
            onOpen(owned)
        } else if model.canGet(workbook) {
            confirmsGet = true
        } else {
            showsPaywall = true
        }
    }

    private func get() {
        let journal = JournalStore.makeWorkbookJournal(workbook, in: context)
        try? context.save()
        onOpen(journal)
    }
}
