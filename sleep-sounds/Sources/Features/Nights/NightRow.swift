import SwiftData
import SwiftUI

/// One night: when, what played, how long, and a one-tap rating until it has one.
struct NightRow: View {
    let session: NightSession

    @Environment(\.modelContext) private var context
    @State private var confirmsRemove = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(NightFormat.night(session.startedAt))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(SoundLibrary.list(session.sounds))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(NightFormat.duration(session.duration))
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }

            if let rating = session.rating {
                Label(rating.title, systemImage: rating == .rested ? "sun.max" : "moon.zzz")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(rating == .rested ? Theme.rested : Theme.muted)
                    .transition(.opacity)
            } else {
                RatingPicker(onRate: rate)
                    .transition(.opacity)
            }
        }
        .padding(.vertical, Theme.Spacing.md)
        .contentShape(.rect)
        .animation(Motion.step, value: session.ratingValue)
        .contextMenu {
            Button("Remove night", systemImage: "trash", role: .destructive) { confirmsRemove = true }
        }
        .confirmationDialog("Remove this night?", isPresented: $confirmsRemove, titleVisibility: .visible) {
            Button("Remove", role: .destructive, action: remove)
        } message: {
            Text("It will disappear from the log and the chart.")
        }
        .sensoryFeedback(.selection, trigger: session.ratingValue)
    }

    private func rate(_ rating: Rating) {
        session.rating = rating
        try? context.save()
    }

    private func remove() {
        context.delete(session)
        try? context.save()
    }
}
