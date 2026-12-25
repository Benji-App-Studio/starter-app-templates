import SwiftUI

struct DiaryTagView: View {
    let tag: DiaryTag

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            if let art = tag.art {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.tagArt, height: Theme.Size.tagArt)
            } else if let symbol = tag.symbol {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
            }
            Text(tag.text)
                .font(Theme.Typeface.quiet)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xxs + 2)
        .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.tag))
    }
}
