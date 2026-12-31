import SwiftUI

extension View {
    /// A pose drawn from above lies down on the floor of the room, away from you.
    func laidOnFloor(_ art: String) -> some View {
        let isFromAbove = ArtFloor.drawnFromAbove.contains(art)
        return rotation3DEffect(.degrees(isFromAbove ? 58 : 0), axis: (1, 0, 0),
                                anchor: UnitPoint(x: 0.5, y: ArtFloor.front(of: art)), perspective: 0.45)
    }
}
