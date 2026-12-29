import SwiftUI

/// The Lock Screen card: a cream page with the pet, what it is doing, the clock and the bar.
struct LockScreenTimer: View {
    let name: String
    let state: FocusActivityAttributes.ContentState
    let isDone: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            PetPicture(state: state, isDone: isDone, size: 72)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(state.line(name: name, isDone: isDone))
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                        if let tag = state.tag {
                            Text(tag)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.inkSoft)
                        }
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    ActivityClock(state: state, isDone: isDone)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: 104, alignment: .trailing)
                }
                ActivityBar(state: state, isDone: isDone)
            }
        }
        .padding(Theme.Spacing.md)
        // Solid paper: a tint alone turns the system's glass yellow.
        .background(Theme.cream)
    }
}
