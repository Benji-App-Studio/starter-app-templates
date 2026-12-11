import SwiftUI

/// A round icon button on a surface disc: close, search, more.
struct CircleButton: View {
    let systemImage: String
    let label: String
    var style: Style = .surface
    let action: () -> Void

    enum Style {
        /// On app backgrounds.
        case surface
        /// On the green desk.
        case desk
        /// On the dark studio around the page.
        case studio
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                // A fixed size: the glyph has to stay inside its 44 pt disc at every text size.
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(foreground)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(background, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private var foreground: Color {
        switch style {
        case .surface: Theme.ink
        case .desk: Theme.deskInk
        case .studio: Theme.studioInk
        }
    }

    private var background: Color {
        switch style {
        case .surface: Theme.raised
        case .desk: Theme.deskRaised
        case .studio: Theme.studioRaised
        }
    }
}
