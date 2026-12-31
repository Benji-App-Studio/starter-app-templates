import SwiftUI

/// The ✕ of the editor and the collage maker. With unsaved work it asks first, from the button itself.
struct CloseButton: View {
    let hasChanges: Bool
    let question: String
    let message: String
    let onClose: () -> Void

    @State private var asks = false

    var body: some View {
        GlyphButton(title: "Close", symbol: "xmark", disc: Theme.Darkroom.control) {
            if hasChanges { asks = true } else { onClose() }
        }
        .confirmationDialog(question, isPresented: $asks, titleVisibility: .visible) {
            Button("Discard", role: .destructive, action: onClose)
            Button("Keep working", role: .cancel) {}
        } message: {
            Text(message)
        }
    }
}
