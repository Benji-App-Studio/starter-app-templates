import SwiftUI

/// The kinds of recurring reminder, each with what it does and its drawing. Choosing one closes the sheet.
struct ReminderTypeSheet: View {
    let choose: (ReminderType) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(ReminderType.allCases) { type in
                    if type != ReminderType.allCases.first {
                        Rectangle().fill(Theme.hairline).frame(height: 1)
                    }
                    Button {
                        choose(type)
                        dismiss()
                    } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(type.title)
                                    .font(Theme.Typeface.cardTitle)
                                    .foregroundStyle(Theme.ink)
                                Text(type.explanation)
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: Theme.Spacing.sm)
                            ArtIcon(name: type.icon, size: 48)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.md)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, Theme.Spacing.sm)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.surface)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.surface)
    }
}
