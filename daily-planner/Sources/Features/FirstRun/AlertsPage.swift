import SwiftUI

/// Asks before iOS does, and shows what a call looks like.
struct AlertsPage: View {
    let sample: TaskDraft?

    var body: some View {
        let start = sample?.startMinute ?? 12 * 60 + 30
        RunPage(title: "Shall we remind you?", text: "When something on your line starts. You can change it for each thing.") {
            VStack(spacing: Theme.Spacing.xl) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: sample?.symbol ?? "fork.knife")
                        .font(.headline)
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: 40, height: 40)
                        .background((sample?.color ?? .sage).color, in: .rect(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(sample?.title ?? "Lunch").font(Theme.Typeface.headline)
                        Text("Now, until \(TimeText.clock(start + (sample?.duration ?? 30))).").font(Theme.Typeface.subheadline)
                    }
                    .foregroundStyle(Theme.ink)
                    Spacer(minLength: 0)
                }
                .card(padding: Theme.Spacing.sm)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Example of a reminder")
                Image(decorative: "lumi-cheer")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 190)
            }
        }
    }
}
