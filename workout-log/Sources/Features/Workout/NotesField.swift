import SwiftUI

/// "Your workout notes…": a growing text field on a card, saved as you type.
struct NotesField: View {
    @Binding var text: String
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        TextField("Workout notes", text: $text, prompt: Text("Your workout notes…").foregroundStyle(Theme.muted), axis: .vertical)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .lineLimit(1...6)
            .focused(isFocused)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .cardBackground()
    }
}
