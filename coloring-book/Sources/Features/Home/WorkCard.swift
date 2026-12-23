import SwiftUI

/// A recent piece on Home: its saved preview with a "continue" mark.
struct WorkCard: View {
    let work: Artwork
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            WorkThumbnail(work: work)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline) }
                .overlay(alignment: .topTrailing) {
                    Image(systemName: work.isFinished ? "checkmark" : "arrow.counterclockwise")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.paperInk)
                        .frame(width: 26, height: 26)
                        .background(.white.opacity(0.92), in: .circle)
                        .overlay { Circle().strokeBorder(Color.black.opacity(0.08)) }
                        .padding(Theme.Spacing.xs)
                }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(work.isFinished ? "\(work.title), finished" : "Continue \(work.title)")
    }
}
