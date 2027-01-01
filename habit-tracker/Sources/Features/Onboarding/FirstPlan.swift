import SwiftUI

/// The first habit in words, made from the answers, and what the app does about what stops people.
struct FirstPlan: View {
    let draft: FirstRunDraft

    private var when: String {
        let days = Weekdays.describe(draft.days)
        guard let time = draft.time, time != .anytime else { return days }
        return "\(days), \(time.title.lowercased())"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            line(draft.name, unitLine)
            line(when, nil)
            if let obstacle = draft.obstacle {
                Theme.hairline.frame(height: 1)
                Text(obstacle.promise(goal: draft.amount))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    private var unitLine: String { draft.amount == "once" ? "Once a day" : "\(draft.amount) a day" }

    private func line(_ title: String, _ detail: String?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(Theme.Typeface.name).foregroundStyle(Theme.ink)
            if let detail { Text(detail).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary) }
        }
    }
}
