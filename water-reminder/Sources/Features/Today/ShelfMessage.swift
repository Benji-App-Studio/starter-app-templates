import SwiftUI

/// One line above the cups, with up to two things to do about it.
struct ShelfMessage: View {
    struct Action: Identifiable {
        let title: String
        let run: () -> Void
        var id: String { title }

        init(_ title: String, run: @escaping () -> Void) {
            self.title = title
            self.run = run
        }
    }

    let text: String
    let actions: [Action]

    var body: some View {
        HStack(spacing: 0) {
            Text(text)
                .font(Theme.Typeface.strong)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .padding(.leading, Theme.Spacing.lg)
            Spacer(minLength: Theme.Spacing.xs)
            ForEach(actions) { action in
                Button(action: action.run) {
                    Text(action.title)
                        .font(Theme.Typeface.strong)
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(SinkStyle())
            }
        }
        .padding(.trailing, Theme.Spacing.xs)
        .frame(minHeight: 52)
        .background(Theme.card, in: .capsule)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
