import SwiftUI

/// A folder affirmation as a square card: its colour or photo with the words on top.
struct AffirmationCardView: View {
    let text: String
    let background: Int
    let foreground: Int
    var photo: Data?
    var hasVoice = false

    var body: some View {
        Color(hex: UInt32(background))
            .overlay {
                if let photo {
                    PhotoView(data: photo, maxPixel: 500)
                        .overlay(Color.black.opacity(0.3))
                }
            }
            .overlay {
                Text(text)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Color(hex: UInt32(foreground)))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .padding(Theme.Spacing.sm)
                    .shadow(color: .black.opacity(photo == nil ? 0 : 0.4), radius: 4)
            }
            .overlay(alignment: .bottomTrailing) {
                if hasVoice {
                    Image(systemName: "waveform")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color(hex: UInt32(foreground)))
                        .padding(Theme.Spacing.xs)
                        .accessibilityLabel("Has your recording")
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .accessibilityElement(children: .combine)
    }
}
