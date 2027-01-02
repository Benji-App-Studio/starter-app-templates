import SwiftUI

/// Sets light or dark for the whole window. `preferredColorScheme` can't do this: a sheet that is open keeps the dark look
/// when the candle goes out and the look of the phone comes back.
struct WindowLook: UIViewRepresentable {
    let scheme: ColorScheme?

    func makeUIView(context: Context) -> Anchor { Anchor() }

    func updateUIView(_ view: Anchor, context: Context) {
        view.style = switch scheme {
        case .dark: .dark
        case .light: .light
        default: .unspecified
        }
    }

    /// An empty view that knows its window.
    final class Anchor: UIView {
        var style = UIUserInterfaceStyle.unspecified { didSet { apply() } }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            apply()
        }

        private func apply() {
            if let window, window.overrideUserInterfaceStyle != style { window.overrideUserInterfaceStyle = style }
        }
    }
}
