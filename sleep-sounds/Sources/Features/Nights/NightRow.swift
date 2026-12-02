import SwiftData
import SwiftUI

/// One night: when, what played, how long (with a bar in its sounds' hues against the longest
/// night listed), and a one-tap rating until it has one.
struct NightRow: View {
    let session: NightSession
    /// The longest night in the log, the bar's full width.
    let longest: TimeInterval

    @Environment(\.modelContext) private var context
    @State private var confirmsRemove = false
    @State private var notice: Notice?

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

            NightLengthBar(hues: session.sounds.map { SoundLibrary.sound($0.id).hue }, share: share)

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
        .accessibilityAction(named: "Remove night") { confirmsRemove = true }
        .confirmationDialog("Remove this night?", isPresented: $confirmsRemove, titleVisibility: .visible) {
            Button("Remove", role: .destructive, action: remove)
        } message: {
            Text("It will disappear from the log and the chart.")
        }
        .sensoryFeedback(.selection, trigger: session.ratingValue)
        .noticeAlert($notice)
    }

    private var share: Double {
        guard longest > 0 else { return 1 }
        return min(1, max(Theme.Proportion.nightBarFloor, session.duration / longest))
    }

    private func rate(_ rating: Rating) {
        session.rating = rating
        do {
            try context.save()
        } catch {
            context.rollback()
            notice = Notice(title: "Rating not saved", message: "Tap how the night went again to save it.")
        }
    }

    private func remove() {
        context.delete(session)
        do {
            try context.save()
        } catch {
            context.rollback()
            notice = Notice(title: "Could not remove", message: "The night is still in the log. Try again.")
        }
    }
}
