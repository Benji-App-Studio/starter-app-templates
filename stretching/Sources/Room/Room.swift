import SwiftUI

/// Noa's studio: a window, a plant, a paper lamp and an empty floor. Everything that happens with Noa
/// happens here, from the first question to the end of a class. The picture is as wide as the space,
/// starts at the top, and its floor goes on to the bottom.
struct Room: View {
    var hour: RoomHour
    /// 0 is the light of the hour, 1 is the lights turned down for a class, with the lamp on.
    var dusk: Double = 0
    /// Where the wall should meet the floor, in points from the top. The room moves up to put it there.
    /// It never moves down, because there is no more wall above the picture.
    var horizonAt: CGFloat?

    /// Height divided by width of the room pictures.
    private static let shape: CGFloat = 2161 / 1206
    /// Where the wall meets the floor, as a part of the picture's height.
    static let horizon: CGFloat = 0.485

    /// Noa's part of the height with very large text: the words need the room.
    static let smallStage: CGFloat = 0.18

    /// Where a page with the room puts its horizon: `stage` is Noa's part of the height, and `top` is
    /// the safe area above her. `height` is the whole screen.
    static func pageHorizon(width: CGFloat, height: CGFloat, top: CGFloat, stage: CGFloat = 0.34) -> CGFloat {
        let space = CGSize(width: width, height: max(170, height * stage))
        return top + Theme.Spacing.xl + space.height - PlayerStage.horizon(in: space)
    }

    /// The height of the picture in a space this large.
    static func pictureHeight(in size: CGSize) -> CGFloat { size.width * shape }

    var body: some View {
        GeometryReader { proxy in
            let height = Self.pictureHeight(in: proxy.size)
            let lift = min(0, (horizonAt ?? .infinity) - height * Self.horizon)
            ZStack(alignment: .top) {
                hour.floor
                ZStack {
                    ForEach(RoomHour.allCases, id: \.self) { each in
                        // Only the picture you see is loaded. The next one melts in over it.
                        if each == hour {
                            Image(each.picture)
                                .resizable()
                                .transition(.opacity)
                        }
                    }
                }
                .frame(width: proxy.size.width, height: height)
                .offset(y: lift)
                .mask {
                    // The last part of the floor goes over into the plain floor colour.
                    LinearGradient(stops: [.init(color: .black, location: 0.62), .init(color: .clear, location: 0.86)],
                                   startPoint: .top, endPoint: .bottom)
                        .offset(y: lift)
                }
                // In the evening the wall gets darker toward the ceiling. iOS picks light words for the
                // status bar from this.
                LinearGradient(colors: [.black.opacity(hour.isDim ? 0.42 : 0), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 130)
                Theme.Lights.down
                    .blendMode(.multiply)
                    .opacity(dusk)
                lamp(width: proxy.size.width, height: height)
                    .offset(y: lift)
                    .opacity(dusk)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
            .clipped()
        }
        .animation(Motion.light, value: hour)
        .accessibilityHidden(true)
    }

    /// The paper lamp's light on the wall and the floor.
    private func lamp(width: CGFloat, height: CGFloat) -> some View {
        RadialGradient(colors: [Theme.Lights.lamp.opacity(0.75), Theme.Lights.lamp.opacity(0.18), .clear],
                       center: .center, startRadius: width * 0.03, endRadius: width * 0.42)
            .frame(width: width, height: width)
            .blendMode(.screen)
            .position(x: width * 0.886, y: height * 0.26)
            .frame(width: width, height: height)
    }
}
