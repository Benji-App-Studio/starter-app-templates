import SwiftUI

/// The picture on an entry: its face, its trophy, or its icon in a tinted circle.
struct DiaryGlyph: View {
    let entry: DiaryEntry
    var size = Theme.Size.diaryGlyph

    var body: some View {
        Group {
            if case .trophy(let trophy) = entry.source {
                TrophyBadge(art: trophy.art, size: size)
            } else if let art = entry.art {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                Image(systemName: entry.symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(entry.kind.ink)
                    .frame(width: size, height: size)
                    .background(entry.kind.tint.opacity(0.16), in: .circle)
            }
        }
        .accessibilityHidden(true)
    }
}
