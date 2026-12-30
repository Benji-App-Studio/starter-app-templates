import SwiftUI

extension Color {
    /// This colour as a surface with the app's soft shadow under it.
    var raised: some ShapeStyle {
        self.shadow(.drop(color: Theme.shadowContact, radius: Theme.Shadow.contactRadius, y: Theme.Shadow.contactY))
            .shadow(.drop(color: Theme.shadowAmbient, radius: Theme.Shadow.ambientRadius, y: Theme.Shadow.ambientY))
    }
}
