import SwiftUI

/// The app's one kind of depth, kept for the counter panel and the craving card: a 28 pt panel on
/// a tight contact shadow and a soft ambient one, both neutral. The only file that draws a shadow.
struct Elevation: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.panel))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.panel)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
            }
            .shadow(color: Theme.shadowContact, radius: Theme.Shadow.contactRadius, y: Theme.Shadow.contactY)
            .shadow(color: Theme.shadowAmbient, radius: Theme.Shadow.ambientRadius, y: Theme.Shadow.ambientY)
    }
}

extension View {
    /// Raises the view onto a panel. Use for the counter panel and the craving card only.
    func elevated() -> some View {
        modifier(Elevation())
    }
}
