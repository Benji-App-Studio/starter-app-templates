import SwiftUI

/// The day sheet's header: what is happening and which day, a remove button for a written day,
/// and close. The confirmation is attached to the remove button it comes from.
struct DaySheetHeader: View {
    let overline: String
    let title: String
    let canDelete: Bool
    @Binding var confirmsDelete: Bool
    let onDelete: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(overline)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: Theme.Spacing.xs)
            if canDelete {
                Button("Remove this day", systemImage: "trash") { confirmsDelete = true }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .confirmationDialog("Remove this day?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Remove", role: .destructive, action: onDelete)
                    } message: {
                        Text("The mood, tags and note for this day are deleted. You can undo it for a few seconds.")
                    }
            }
            Button("Close", systemImage: "xmark", action: onClose)
                .labelStyle(.iconOnly)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.lifted, in: .circle)
        }
        .font(Theme.Typeface.headline)
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
