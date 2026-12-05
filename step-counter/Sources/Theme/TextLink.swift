import SwiftUI

/// A text-only button whose tap area is at least 44 pt, however short the word.
struct TextLink: View {
    let title: String
    var alignment: Alignment = .center
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap, alignment: alignment)
                .contentShape(.rect)
        }
    }
}
