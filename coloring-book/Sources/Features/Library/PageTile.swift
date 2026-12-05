import SwiftUI

/// A page in a grid or a row: its line art on a white card with the title underneath. A lock
/// marks pages that need the subscription; a tag marks today's free page.
struct PageTile: View {
    let page: ColoringPage
    var showsTitle = true
    let action: () -> Void

    @Environment(AppModel.self) private var model

    private var isToday: Bool { Library.daily().id == page.id }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                PageThumbnail(pageID: page.id)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline)
                    }
                    .overlay(alignment: .topLeading) {
                        if isToday {
                            Text("Free today")
                                .font(Theme.Typeface.kicker)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.accent, in: .capsule)
                                .padding(Theme.Spacing.xs)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if !model.canColor(page) {
                            Image(systemName: "lock.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(width: 26, height: 26)
                                .background(Theme.paperInk.opacity(0.72), in: .circle)
                                .padding(Theme.Spacing.xs)
                        } else if model.isFavorite(page) {
                            Image(systemName: "heart.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 26, height: 26)
                                .background(.white, in: .circle)
                                .overlay { Circle().strokeBorder(Color.black.opacity(0.08)) }
                                .padding(Theme.Spacing.xs)
                        }
                    }
                if showsTitle {
                    Text(page.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityAddTraits(.isButton)
    }

    private var label: String {
        var parts = [page.title]
        if isToday { parts.append("free today") }
        if !model.canColor(page) { parts.append("locked") }
        if model.isFavorite(page) { parts.append("favorite") }
        return parts.joined(separator: ", ")
    }
}
