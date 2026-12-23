import SwiftUI

/// "Your report for the previous week is here!" with a way to pick other dates.
struct ReportCard: View {
    let onOpen: () -> Void
    let onCustom: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .chart, size: Theme.Size.avatar)
                Text("Your report for the previous week is here!")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: Theme.Spacing.sm) {
                Button(action: onOpen) {
                    Text("Check it out")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PrimaryPressStyle())
                LinkButton(title: "Custom", ink: Theme.accent, action: onCustom)
            }
        }
        .card(padding: Theme.Spacing.lg)
    }
}
