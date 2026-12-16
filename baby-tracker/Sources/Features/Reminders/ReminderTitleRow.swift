import SwiftUI

/// "Title" in serif with the text typed on the right in SF.
struct ReminderTitleRow: View {
    @Binding var title: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Title")
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
            TextField("What to remind you of", text: $title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.trailing)
                .submitLabel(.done)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
    }
}
