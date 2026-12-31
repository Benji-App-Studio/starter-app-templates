import SwiftUI

/// The room for a class. When the lights go down, the front of the floor gets dark, because the words
/// and the controls stand there.
struct ClassRoom: View {
    let hour: RoomHour
    let dusk: Double
    let horizonAt: CGFloat?

    var body: some View {
        Room(hour: hour, dusk: dusk, horizonAt: horizonAt)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, Theme.Player.background.opacity(0.92)], startPoint: .top, endPoint: .bottom)
                    .containerRelativeFrame(.vertical) { height, _ in height * 0.52 }
                    .opacity(dusk)
            }
    }
}
