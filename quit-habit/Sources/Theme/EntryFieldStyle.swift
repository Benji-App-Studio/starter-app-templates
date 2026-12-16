import SwiftUI

/// A typed answer (name, year, count, price): bold accent text centred in an outlined field that takes
/// the 2 pt accent outline while it is focused.
struct EntryFieldStyle: ViewModifier {
    let isFocused: Bool
    var alignment: TextAlignment = .center

    func body(content: Content) -> some View {
        content
            .font(Theme.Typeface.entry)
            .foregroundStyle(Theme.accentInk)
            .tint(Theme.accent)
            .multilineTextAlignment(alignment)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.field)
            .selectionOutline(isFocused)
    }
}

extension View {
    func entryField(isFocused: Bool, alignment: TextAlignment = .center) -> some View {
        modifier(EntryFieldStyle(isFocused: isFocused, alignment: alignment))
    }
}
