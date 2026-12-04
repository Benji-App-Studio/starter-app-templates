import SwiftUI

/// The square image shared for an affirmation or a test result: Pip, the line, and the app name.
struct ShareCardView: View {
    let text: String
    var caption: String?
    var art = "pip-stars"

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(height: 150)
            if let caption {
                Text(caption.uppercased())
                    .font(Theme.Typeface.tiny)
                    .kerning(1)
                    .foregroundStyle(Theme.Tint.sunInk)
            }
            Text(text)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Color(light: 0x2B2230, dark: 0x2B2230))
                .multilineTextAlignment(.center)
            Text(AppConfig.name)
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Color(light: 0x6B5F70, dark: 0x6B5F70))
        }
        .padding(Theme.Spacing.xl)
        .frame(width: 340, height: 400)
        .background(Color(light: 0xFFF0CC, dark: 0xFFF0CC), in: .rect(cornerRadius: Theme.Radius.sheet))
    }

    /// The card drawn to an image for the share sheet.
    @MainActor
    func image(scale: CGFloat) -> Image {
        let renderer = ImageRenderer(content: environment(\.colorScheme, .light))
        renderer.scale = scale
        return renderer.uiImage.map(Image.init(uiImage:)) ?? Image("pip-stars")
    }
}
