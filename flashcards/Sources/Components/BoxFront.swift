import SwiftUI

/// The front panel of a card box: rounded corners with a thumb notch in the top edge.
nonisolated struct BoxFront: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = rect.width * 0.075
        let notch = rect.width * 0.13
        let thumb = CGRect(x: rect.midX - notch, y: rect.minY - notch * 1.15, width: notch * 2, height: notch * 2)
        return Path(roundedRect: rect, cornerRadius: radius, style: .continuous).subtracting(Path(ellipseIn: thumb))
    }
}
