import SwiftUI

/// "Total time  12m 4s", counting while a timer runs.
struct TotalTimeRow: View {
    let draft: LogDraft

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            FormRow(label: "Total time") {
                Text(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
            }
        }
    }
}
