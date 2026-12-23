import SwiftUI

/// A piece in My Work: the saved preview on a white card, its name and when it was last touched.
struct WorkTile: View {
    let work: Artwork
    let onOpen: () -> Void
    let onMore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button(action: onOpen) {
                WorkThumbnail(work: work)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline) }
                    .overlay(alignment: .topLeading) {
                        if work.isFinished {
                            Label("Finished", systemImage: "checkmark")
                                .font(Theme.Typeface.kicker)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.accent, in: .capsule)
                                .padding(Theme.Spacing.xs)
                                .transition(.scale(scale: 0.8).combined(with: .opacity))
                        }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Open \(work.title)")

            HStack(alignment: .top, spacing: Theme.Spacing.xxs) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(work.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(work.updatedAt, format: .relative(presentation: .named))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Button(action: onMore) {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("\(work.title) options")
            }
        }
        .animation(Motion.quick, value: work.isFinished)
    }
}
