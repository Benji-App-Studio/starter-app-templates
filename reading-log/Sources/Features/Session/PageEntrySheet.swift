import SwiftUI

/// A small sheet that asks for a page number and keeps it inside the book.
struct PageEntrySheet: View {
    let title: String
    let message: String
    let button: String
    let initial: Int
    let limit: Int
    let onSave: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var isTyping: Bool

    private var page: Int? { Int(text) }

    private var problem: String? {
        guard let page else { return nil }
        return page > limit ? "This book has \(limit) pages." : nil
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: title) { dismiss() }
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                FormField(title: "Page", text: $text, keyboard: .numberPad, problem: problem)
                    .focused($isTyping)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            PrimaryButton(title: button, isEnabled: page != nil && problem == nil) {
                if let page { onSave(max(page, 0)) }
                dismiss()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .onAppear {
            text = String(initial)
            isTyping = true
        }
    }
}
