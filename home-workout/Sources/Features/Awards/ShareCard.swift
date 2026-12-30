import SwiftUI

/// The picture you share: a red card with the partner or a badge, what you did, and the app's name.
/// It has fixed sizes and colors, because it is drawn to a picture, not shown on the screen.
struct ShareCard: View {
    /// An asset name: a partner's pose or a badge.
    let art: String
    let title: String
    let line: String
    var stats: [(value: String, label: String)] = []

    /// 1080 x 1350 pixels at a scale of 3, the tall shape most apps show in full.
    static let size = CGSize(width: 360, height: 450)
    static let scale: CGFloat = 3

    /// Without the row of numbers the picture takes its place.
    private var artSize: CGFloat { stats.isEmpty ? 256 : 200 }

    var body: some View {
        VStack(spacing: 0) {
            Image(decorative: art)
                .resizable()
                .scaledToFit()
                .padding(art.hasPrefix("badge-") ? 48 : 18)
                .frame(width: artSize, height: artSize)
                .background(.white, in: .circle)
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .padding(.top, 18)
            Text(line)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(2)
                .padding(.top, 4)
            if !stats.isEmpty {
                HStack(spacing: 0) {
                    ForEach(stats, id: \.label) { stat in
                        VStack(spacing: 0) {
                            Text(stat.value).font(.system(size: 28, weight: .bold, design: .rounded))
                            Text(stat.label).font(.system(size: 13, weight: .medium)).opacity(0.85)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 16)
            }
            Spacer(minLength: 0)
            Text(AppConfig.name)
                .font(.system(size: 18, weight: .heavy))
                .foregroundStyle(.white)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .padding(.top, 30)
        .padding(.bottom, 22)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(Theme.accent)
        .environment(\.colorScheme, .light)
        .dynamicTypeSize(.large)
    }

    /// The card as a picture.
    var image: Image? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = Self.scale
        renderer.isOpaque = true
        return renderer.uiImage.map(Image.init)
    }
}

extension ShareCard {
    init(session: WorkoutSession, partner: Partner, streak: Int) {
        self.init(
            art: partner.art("cheer"),
            title: session.title,
            line: streak > 1 ? "Done, and a \(streak) day streak" : "Workout done",
            stats: [
                ("\(session.minutes)", session.minutes == 1 ? "Minute" : "Minutes"),
                ("\(session.movesDone)", session.movesDone == 1 ? "Move" : "Moves"),
                ("\(session.calories)", "Calories, about"),
            ]
        )
    }

    init(award: Award) {
        self.init(art: award.badge, title: award.title, line: award.detail)
    }
}
