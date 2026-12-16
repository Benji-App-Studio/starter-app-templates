import SwiftUI

/// The X on the paywall screens and sheets: the round header button.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        ChromeButton(symbol: "xmark", label: "Close", action: action)
    }
}
