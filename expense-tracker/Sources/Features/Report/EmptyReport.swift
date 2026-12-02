import SwiftUI

/// The report before anything is logged: three drawn bars, one sentence, one action.
struct EmptyReport: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            WaitingBars()
                .frame(width: Theme.Size.illustration, height: Theme.Size.illustration)
            Text("Log an expense and this month appears here, with the five before it.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onAdd) {
                Text("Add an expense")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.hit)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .padding(.top, Theme.Spacing.xs)
    }
}
