import SwiftUI

/// The "+" menu: new deck, new folder, import from a CSV file.
struct CreateMenuSheet: View {
    @Environment(\.dismiss) private var dismiss
    let showsFolder: Bool
    let onNewDeck: () -> Void
    let onNewFolder: () -> Void
    let onImport: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Create")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .padding(.bottom, Theme.Spacing.xs)
            row("New deck", detail: "Start a set of cards", symbol: "rectangle.stack.badge.plus", action: onNewDeck)
            if showsFolder {
                row("New folder", detail: "Group decks by subject", symbol: "folder.badge.plus", action: onNewFolder)
            }
            row("Import cards", detail: "From a CSV file: front, back", symbol: "square.and.arrow.down", action: onImport)
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.height(showsFolder ? 330 : 260), .medium])
        .presentationBackground(Theme.background)
    }

    private func row(_ title: String, detail: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button {
            dismiss()
            action()
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 40, height: 40)
                    .background(Theme.accentSoft, in: .rect(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Text(detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                }
                Spacer()
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
    }
}
