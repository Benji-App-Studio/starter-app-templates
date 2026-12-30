import SwiftUI

/// One entry in full: its face, every value logged with it, the words written, and a line from the
/// app on what it means.
struct DiaryDetailView: View {
    let entry: DiaryEntry
    /// Nil for entries that stay.
    let onDelete: (() -> Void)?
    @State private var confirmsDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(entry.label)
                        .font(Theme.Typeface.masthead)
                        .tracking(Theme.Tracking.masthead)
                        .foregroundStyle(entry.kind.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(entry.date, format: .dateTime.weekday(.wide).day().month(.wide).year().hour().minute())
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                HStack(spacing: Theme.Spacing.md) {
                    DiaryGlyph(entry: entry, size: Theme.Size.faceLarge)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(entry.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        if let strength = entry.strength {
                            StrengthMeter(before: strength.before, after: strength.after)
                        } else if let subtitle = entry.subtitle, entry.aside == nil {
                            Text(subtitle)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
                .card()
                .accessibilityElement(children: .combine)
                if !entry.fields.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(entry.fields) { field in
                            if field.id != entry.fields.first?.id {
                                Theme.hairline.frame(height: Theme.Stroke.hairline)
                            }
                            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
                                Text(field.label)
                                    .font(Theme.Typeface.label)
                                    .foregroundStyle(Theme.secondary)
                                Spacer(minLength: 0)
                                Text(field.value)
                                    .font(Theme.Typeface.labelStrong)
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.trailing)
                            }
                            .padding(.vertical, Theme.Spacing.sm)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .card(padding: Theme.Spacing.card)
                }
                ForEach(entry.notes) { note in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(note.label)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(note.value)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Theme.Spacing.md)
                            .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.bubble))
                    }
                }
                if let aside = entry.aside {
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        Image(systemName: "sparkles")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(entry.kind.ink)
                            .accessibilityHidden(true)
                        Text(aside)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(Theme.Spacing.md)
                    .background(entry.kind.tint.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.bubble))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        .toolbar {
            if let onDelete {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Delete entry", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .tint(Theme.danger)
                        .confirmationDialog("Delete this entry?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                            Button("Delete", role: .destructive, action: onDelete)
                        } message: {
                            Text("It leaves your Diary and your figures. This cannot be undone.")
                        }
                }
            }
        }
    }
}
