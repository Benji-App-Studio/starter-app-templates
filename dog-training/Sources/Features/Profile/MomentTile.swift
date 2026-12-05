import SwiftUI

/// One moment in the grid: the photo with its caption over the bottom edge.
struct MomentTile: View {
    let moment: Moment

    var body: some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image = UIImage(data: moment.photo) {
                    Image(uiImage: image).resizable().scaledToFill()
                }
            }
            .overlay(alignment: .bottomLeading) {
                Text(moment.caption)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.surface.opacity(0.9), in: .capsule)
                    .padding(Theme.Spacing.xs)
                    .lineLimit(1)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.small))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(moment.caption), \(moment.date.formatted(date: .abbreviated, time: .omitted))")
    }
}
