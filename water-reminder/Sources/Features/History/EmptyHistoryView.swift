import SwiftUI

/// No drinks in the last 30 days: a glass, one sentence, one action.
struct EmptyHistoryView: View {
    let onShowToday: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            StillGlass(level: Theme.Fill.history)
                .frame(width: Theme.Size.emptyGlass)
            Text("Every day you log gets a bar here, and the days you reach the goal build your streak.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Go to today", action: onShowToday)
                .font(Theme.Typeface.body.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.hit)
                .buttonStyle(.borderless)
        }
        .padding(.top, Theme.Spacing.xl)
    }
}
