import SwiftUI
import UIKit

extension UIApplication {
    /// Puts the keyboard away, whichever field has it.
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// Adds a "Done" key above the keyboard, for a page without a pinned button. A number pad has no Return
/// key, so without this it could cover the controls under the field.
struct KeyboardDone: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { UIApplication.shared.endEditing() }
                    .fontWeight(.semibold)
            }
        }
    }
}

/// Keeps `isUp` true while the keyboard is on screen.
struct KeyboardWatch: ViewModifier {
    @Binding var isUp: Bool

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in isUp = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in isUp = false }
    }
}

extension View {
    func keyboardDone() -> some View { modifier(KeyboardDone()) }
    func watchKeyboard(_ isUp: Binding<Bool>) -> some View { modifier(KeyboardWatch(isUp: isUp)) }
}
