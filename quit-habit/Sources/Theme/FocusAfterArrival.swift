import SwiftUI

/// Opens the keyboard once the page has arrived, so the two movements never fight.
struct FocusAfterArrival: ViewModifier {
    @FocusState.Binding var isFocused: Bool

    func body(content: Content) -> some View {
        content.task {
            try? await Task.sleep(for: Motion.beforeKeyboard)
            if !Task.isCancelled { isFocused = true }
        }
    }
}

extension View {
    func focusAfterArrival(_ isFocused: FocusState<Bool>.Binding) -> some View {
        modifier(FocusAfterArrival(isFocused: isFocused))
    }
}
