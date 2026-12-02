import SwiftUI

struct NextMilestoneRemaining: View {
    let progress: MilestoneProgress

    var body: some View {
        if progress.next != nil {
            Text("in \(DurationText.long(progress.remaining))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.goldInk)
                .monospacedDigit()
                .lineLimit(1)
        }
    }
}
