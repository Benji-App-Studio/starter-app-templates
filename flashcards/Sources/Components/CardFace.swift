import SwiftUI

/// One side of an index card, drawn with the deck's appearance. The answer side repeats the question
/// above a ruled line. Long texts get smaller and then scroll inside the card.
struct CardFace: View {
    /// Grows the deck's chosen text size with Dynamic Type.
    @ScaledMetric(relativeTo: .title2) private var textScale: CGFloat = 1
    let side: CardSide
    /// The words of the other side, printed small above the ruled line.
    var question: String?
    var appearance = CardAppearance()
    var onSpeak: (() -> Void)?

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                if let question {
                    header(question)
                }
                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        if let photo = side.photo {
                            CardPhoto(data: photo)
                                .frame(maxHeight: proxy.size.height * (side.text.isEmpty ? 0.72 : 0.46))
                        }
                        if !side.text.isEmpty {
                            words(width: proxy.size.width - Theme.Spacing.xl * 2)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.xl)
                    .padding(.vertical, Theme.Spacing.md)
                    .frame(maxWidth: .infinity)
                }
                .defaultScrollAnchor(.center, for: .alignment)
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                // A card that comes back from the pile starts tiny, and the soft edge stayed over its words.
                .scrollEdgeEffectHidden(true)
                if onSpeak != nil, side.isSpoken { Color.clear.frame(height: Theme.Size.tap) }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if let onSpeak, side.isSpoken { speakButton(onSpeak) }
        }
        .background(appearance.style.background, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.flashcard).strokeBorder(Theme.hairline) }
        .clipShape(.rect(cornerRadius: Theme.Radius.flashcard))
    }

    private func header(_ question: String) -> some View {
        VStack(spacing: 0) {
            Text(question)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(appearance.style.ink.opacity(0.62))
                .lineLimit(2)
                .multilineTextAlignment(alignment)
                .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.vertical, Theme.Spacing.md)
            Rectangle()
                .fill(Theme.ruled)
                .frame(height: 1.5)
        }
    }

    private func words(width: CGFloat) -> some View {
        Text(side.text)
            .font(.system(size: size(width: width), weight: .semibold, design: appearance.font.design))
            .foregroundStyle(appearance.style.ink)
            .multilineTextAlignment(alignment)
            .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
    }

    private func speakButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label("Listen", systemImage: "speaker.wave.2.fill")
                .labelStyle(.iconOnly)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(appearance.style.ink.opacity(0.55))
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(appearance.style.ink.opacity(0.06), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .padding(Theme.Spacing.sm)
    }

    private var alignment: TextAlignment { appearance.centered ? .center : .leading }

    /// One word is printed large, a sentence smaller, and the longest word always fits on its line.
    private func size(width: CGFloat) -> CGFloat {
        // A flag or a sign on its own is the picture of the card.
        let isSign = side.text.count <= 2 && !side.isSpoken
        let base = switch side.text.count {
        case _ where isSign: appearance.size * 4
        case ..<14: appearance.size * 1.35
        case ..<48: appearance.size
        case ..<110: appearance.size * 0.8
        default: appearance.size * 0.66
        }
        let longest = side.text.split(whereSeparator: \.isWhitespace).map(\.count).max() ?? 1
        return min(base * (side.photo == nil ? 1 : 0.72) * textScale, max(12, width / (CGFloat(longest) * 0.6)))
    }
}
