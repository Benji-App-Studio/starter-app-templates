import SwiftUI

/// One saved session: a small dial turned to its length, the label and times, the minutes.
/// Swipe or long-press to delete, with a confirmation.
struct SessionRow: View {
    let session: FocusSession
    let onDelete: (FocusSession) -> Void
    @State private var confirmsDelete = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            MiniDial(minutes: session.minutes)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(session.label)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text("\(TimeFormat.time(session.startedAt)) to \(TimeFormat.time(session.endedAt))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text("\(session.minutes)")
                    .font(Theme.Typeface.numeralRow)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text("min")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .fixedSize()
        }
        .padding(.vertical, Theme.Spacing.xs)
        .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .accessibilityElement(children: .combine)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
        }
        .contextMenu {
            Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
        }
        .confirmationDialog("Delete this session?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { onDelete(session) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("\(TimeFormat.minutes(session.minutes)) of \(session.label) will be removed.")
        }
    }
}
