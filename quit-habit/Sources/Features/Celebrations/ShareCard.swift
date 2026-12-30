import SwiftUI

/// The square picture that is shared: the sky, the trophy or Nimbus, the words and the app's name.
struct ShareCard: View {
    let art: Art
    let title: String
    let text: String

    static let side: CGFloat = 360

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            art.image
                .resizable()
                .scaledToFit()
                .frame(height: 118)
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineLimit(3)
                .minimumScaleFactor(Theme.Scale.title)
            if !text.isEmpty {
                Text(text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(3)
                    .minimumScaleFactor(Theme.Scale.title)
            }
            Spacer(minLength: 0)
            HStack(spacing: Theme.Spacing.xs) {
                Art.brandMark.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                    .clipShape(.rect(cornerRadius: Theme.Radius.brandMark / 2))
                Text(AppConfig.name)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
            }
        }
        .multilineTextAlignment(.center)
        .padding(Theme.Spacing.xl)
        .frame(width: Self.side, height: Self.side)
        .background {
            Canvas { context, size in
                SkyPainter(haze: 0.22, sun: 0.86, hills: 1, walk: 0.3, storm: 0, isNight: false)
                    .paint(in: &context, size: size, headroom: 0, time: 0)
            }
        }
        .environment(\.colorScheme, .light)
        .dynamicTypeSize(.large)
    }

    func picture() -> Image? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 3
        return renderer.uiImage.map(Image.init(uiImage:))
    }
}
