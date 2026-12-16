import SwiftUI

/// The table of contents pinned to the bottom of an article. Closed it is one tinted bar; open, it lists
/// every section, and choosing one scrolls the article there.
struct GuideContents: View {
    let sections: [GuideSection]
    let tint: Color
    @Binding var isOpen: Bool
    let select: (GuideSection) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(Motion.card) { isOpen.toggle() }
            } label: {
                ZStack {
                    Text("Table of contents")
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                    HStack {
                        Spacer()
                        Image(systemName: "chevron.up")
                            .font(.body.weight(.regular))
                            .foregroundStyle(Theme.ink)
                            .rotationEffect(.degrees(isOpen ? 180 : 0))
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: 52)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint(isOpen ? "Closes the list of sections" : "Lists the sections of this article")
            if isOpen {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(sections) { section in
                            Rectangle().fill(Theme.hairline).frame(height: 1)
                            Button {
                                select(section)
                            } label: {
                                HStack(spacing: Theme.Spacing.sm) {
                                    Text(section.heading)
                                        .font(Theme.Typeface.body)
                                        .foregroundStyle(Theme.ink)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: Theme.Spacing.xs)
                                    Image(systemName: "chevron.right")
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(Theme.muted)
                                }
                                .padding(.horizontal, Theme.Spacing.lg)
                                .frame(minHeight: Theme.Size.row)
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(maxHeight: 360)
                .background(Theme.surface)
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .background(tint, in: UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 16, topTrailingRadius: 16))
        .shadow(color: Theme.ink.opacity(0.08), radius: 8, y: -2)
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}
