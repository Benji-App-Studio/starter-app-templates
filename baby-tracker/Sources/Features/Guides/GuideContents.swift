import SwiftUI

/// The table of contents pinned to the bottom of an article. Closed it is one tinted bar; open, it lists
/// every section, and choosing one scrolls the article there.
struct GuideContents: View {
    /// The closed bar; the article keeps this much free at its end.
    static let barHeight: CGFloat = 52

    let sections: [GuideSection]
    let tint: Color
    @Binding var isOpen: Bool
    let select: (GuideSection) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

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
                .frame(minHeight: Self.barHeight)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint(isOpen ? "Closes the list of sections" : "Lists the sections of this article")
            if isOpen {
                Group {
                    if typeSize.isAccessibilitySize {
                        ScrollView { list }.frame(height: 360)
                    } else {
                        list
                    }
                }
                .background(Theme.surface)
                .transition(Unfold())
            }
        }
        .background(tint)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .shadow(color: Theme.ink.opacity(0.12), radius: 12, y: 4)
        .padding(.horizontal, Theme.Spacing.gutter)
        .sensoryFeedback(.selection, trigger: isOpen)
    }

    private var list: some View {
        FormGroup {
            ForEach(sections) { section in
                Button { select(section) } label: {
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
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(minHeight: Theme.Size.row)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
