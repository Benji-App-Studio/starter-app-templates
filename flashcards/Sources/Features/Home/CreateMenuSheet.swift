import SwiftUI

/// The "+" menu: new deck, new folder, import from a CSV file.
struct CreateMenuSheet: View {
    @Environment(\.dismiss) private var dismiss
    let showsFolder: Bool
    let onNewDeck: () -> Void
    let onNewFolder: () -> Void
    let onImport: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            SheetHeader(title: "Create") { dismiss() }
                .padding(.bottom, Theme.Spacing.xxs)
            SheetRow(title: "New deck", detail: "Start a set of cards", symbol: "rectangle.stack.badge.plus") { pick(onNewDeck) }
            if showsFolder {
                SheetRow(title: "New folder", detail: "Group decks by subject", symbol: "folder.badge.plus") { pick(onNewFolder) }
            }
            SheetRow(title: "Import cards", detail: "From a CSV file: front, back", symbol: "square.and.arrow.down") { pick(onImport) }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .presentationDetents([.height(showsFolder ? 300 : 236), .medium])
        .presentationCornerRadius(Theme.Radius.tray)
        .presentationBackground(Theme.surface)
    }

    private func pick(_ action: () -> Void) {
        dismiss()
        action()
    }
}
