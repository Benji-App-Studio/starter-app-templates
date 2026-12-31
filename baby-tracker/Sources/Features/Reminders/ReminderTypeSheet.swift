import SwiftUI

/// The kinds of recurring reminder that fit the profile, each with what it does and its drawing.
/// Choosing one closes the sheet.
struct ReminderTypeSheet: View {
    let types: [ReminderType]
    let choose: (ReminderType) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Recurring reminder", symbol: "xmark", label: "Close", action: { dismiss() }) { EmptyView() }
            ScrollView {
                FormGroup {
                    ForEach(types) { type in
                        Button {
                            choose(type)
                            dismiss()
                        } label: {
                            HStack(spacing: Theme.Spacing.md) {
                                ArtIcon(name: type.icon, size: 44)
                                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                    Text(type.title)
                                        .font(Theme.Typeface.rowLabel)
                                        .foregroundStyle(Theme.ink)
                                    Text(type.explanation)
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.vertical, Theme.Spacing.md)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
    }
}
