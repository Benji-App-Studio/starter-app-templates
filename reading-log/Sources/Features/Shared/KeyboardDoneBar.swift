import SwiftUI

/// A "Done" button above the keyboard, for number pads that have no return key.
struct KeyboardDoneBar: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { Keyboard.dismiss() }
                    .fontWeight(.semibold)
            }
        }
    }
}

extension View {
    func keyboardDoneBar() -> some View {
        modifier(KeyboardDoneBar())
    }
}
