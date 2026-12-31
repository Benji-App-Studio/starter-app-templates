import SwiftData
import SwiftUI

/// Classes you scheduled with the + button, soonest first. The menu removes one.
struct ScheduledSection: View {
    let items: [ScheduledClass]
    @Environment(\.modelContext) private var context

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Scheduled classes")
            VStack(spacing: 0) {
                ForEach(items) { scheduled in
                    if let item = Catalog.stretchClass(scheduled.classID) {
                        HStack(spacing: Theme.Spacing.sm) {
                            NavigationLink(value: ClassRoute(classID: item.id, source: scheduled.id.uuidString)) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    Image(item.art)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 52, height: 52)
                                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                                        .accessibilityHidden(true)
                                        .zoomSource(scheduled.id.uuidString)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(Theme.Typeface.headline)
                                            .foregroundStyle(Theme.ink)
                                        Text(scheduled.date.spokenDay)
                                            .font(Theme.Typeface.caption)
                                            .foregroundStyle(Theme.secondary)
                                    }
                                    .multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                    if scheduled.remind {
                                        Image(systemName: "bell.fill")
                                            .font(.caption)
                                            .foregroundStyle(Theme.muted)
                                            .accessibilityLabel("Reminder on")
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(PressStyle())
                            Menu {
                                Button("Remove", systemImage: "trash", role: .destructive) { remove(scheduled) }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .foregroundStyle(Theme.secondary)
                                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                    .contentShape(.rect)
                            }
                            .accessibilityLabel("More for \(item.title)")
                        }
                        .padding(.vertical, Theme.Spacing.xs)
                        if scheduled.id != items.last?.id {
                            Divider().overlay(Theme.hairline)
                        }
                    }
                }
            }
            .card(padding: Theme.Spacing.sm)
        }
    }

    private func remove(_ scheduled: ScheduledClass) {
        context.delete(scheduled)
        try? context.save()
    }
}
