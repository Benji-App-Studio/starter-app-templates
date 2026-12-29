import SwiftUI

/// One finished batch: when, for what, how long, and what came out of the oven.
struct BatchRow: View {
    @Environment(RoomStore.self) private var room
    let session: FocusSession
    let onTag: () -> Void

    var body: some View {
        Button(action: onTag) {
            HStack(spacing: Theme.Spacing.sm) {
                TagDot(color: session.tag.isEmpty ? Theme.creamDeep : room.color(of: session.tag))
                VStack(alignment: .leading, spacing: 0) {
                    Text(session.tag.isEmpty ? TagConfig.none : session.tag)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                    Text(session.endedAt.formatted(.dateTime.weekday(.abbreviated).hour().minute()).uppercased())
                        .font(Theme.Typeface.aside)
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text(BakeryLog.length(session.minutes))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                PriceTag(price: .cookies(session.cookies))
                    .frame(minWidth: 58, alignment: .trailing)
            }
            .frame(minHeight: Theme.Size.hit + Theme.Spacing.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Changes what it was for")
    }
}
