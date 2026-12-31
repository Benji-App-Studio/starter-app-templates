import SwiftUI

/// A deck as an object: a printed card box with a thumb notch. Cards that are ready today stand out of
/// the top. Its height is 1.42 times its width, the room for the standing cards included.
struct DeckBox: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let cover: DeckCover
    let title: String
    let width: CGFloat
    /// How many cards stand out of the box, from 0 to 3.
    var standing = 0
    /// 1 holds the standing cards high above the box, 0 lets them drop in one by one.
    var lift: CGFloat = 0

    /// Height of the whole box and of its front for a given width.
    static func height(_ width: CGFloat) -> CGFloat { frontHeight(width) + room(width) }
    static func frontHeight(_ width: CGFloat) -> CGFloat { width * 1.3 }
    private static func room(_ width: CGFloat) -> CGFloat { width * 0.12 }

    var body: some View {
        let radius = width * 0.075
        ZStack(alignment: .bottom) {
            // The back wall, seen through the notch.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(cover.shade)
                .frame(width: width, height: Self.frontHeight(width))
            ForEach(0..<min(3, standing), id: \.self) { card in
                RoundedRectangle(cornerRadius: width * 0.05, style: .continuous)
                    .fill(Theme.paper)
                    .overlay {
                        RoundedRectangle(cornerRadius: width * 0.05, style: .continuous).strokeBorder(Theme.paperEdge)
                    }
                    .frame(width: width * 0.87, height: Self.frontHeight(width) * 0.9)
                    .rotationEffect(.degrees([2.6, -1.8, 0.4][card] + lift * [14, -12, 9][card]), anchor: .bottom)
                    .offset(y: -room * [0.96, 0.66, 0.34][card] - Self.frontHeight(width) * 0.1 - lift * 620)
                    .animation(reduceMotion ? nil : Motion.drop(card), value: lift)
            }
            front
        }
        .frame(width: width, height: Self.height(width), alignment: .bottom)
        .accessibilityHidden(true)
    }

    private var room: CGFloat { Self.room(width) }

    private var front: some View {
        Image(cover.art)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: Self.frontHeight(width), alignment: .center)
            .overlay(alignment: .bottomLeading) {
                Text(title)
                    .font(Theme.Typeface.cover(width * 0.135))
                    .lineSpacing(-width * 0.02)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(cover.ink)
                    .padding(.horizontal, width * 0.085)
                    .padding(.bottom, width * 0.075)
                    .frame(width: width, height: width * 0.4, alignment: .bottomLeading)
            }
            .overlay {
                // The fold on the left and the light on the cut edge make it a box, not a tile.
                HStack(spacing: 0) {
                    LinearGradient(colors: [.black.opacity(0.16), .black.opacity(0.03)], startPoint: .leading, endPoint: .trailing)
                        .frame(width: width * 0.035)
                    Rectangle().fill(.white.opacity(0.18)).frame(width: max(0.5, width * 0.006))
                    Spacer(minLength: 0)
                }
            }
            .clipShape(BoxFront())
            .overlay { BoxFront().stroke(.white.opacity(0.22), lineWidth: 1) }
            .background { BoxFront().fill(cover.shade).shadow(color: .black.opacity(0.2), radius: width * 0.05, y: width * 0.03) }
    }
}
