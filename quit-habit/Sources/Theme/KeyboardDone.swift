import SwiftUI
import UIKit

/// Adds a "Done" key above the keyboard. A number pad has no Return key and a multi-line field
/// keeps the keyboard up, so without this the keyboard can cover the controls under the field.
struct KeyboardDone: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done", action: Self.dismiss)
                    .fontWeight(.semibold)
            }
        }
    }

    private static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension View {
    func keyboardDone() -> some View {
        modifier(KeyboardDone())
    }
}
