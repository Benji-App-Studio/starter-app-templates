import SwiftData
import SwiftUI

/// Medical and vaccine entries under date headings, full width, with a switch between the two and Add.
struct HealthListView: View {
    @State var kind: LogKind
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Query(sort: \LogEntry.start, order: .reverse) private var all: [LogEntry]
    @Query private var babies: [Baby]
    @State private var route: LogRoute?

    private var entries: [LogEntry] { all.filter { $0.profileID == profileID && $0.kind == kind } }

    private var days: [(day: Date, entries: [LogEntry])] {
        let groups = Dictionary(grouping: entries) { Calendar.current.startOfDay(for: $0.start) }
        return groups.keys.sorted(by: >).map { ($0, groups[$0] ?? []) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SegmentedPicker(options: [(LogKind.medical, "Medical"), (LogKind.vaccine, "Vaccine")], selection: $kind)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.md)
                if entries.isEmpty {
                    EmptyNote(icon: kind.icon, title: "No \(kind.title.lowercased()) entries yet",
                              message: kind == .vaccine ? "Save the vaccines from each visit to keep them in one place." : "Log temperatures and medicine doses here.")
                } else {
                    ForEach(days, id: \.day) { group in
                        Text(group.day.formatted(date: .abbreviated, time: .omitted))
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .padding(.top, Theme.Spacing.md)
                            .padding(.bottom, Theme.Spacing.xs)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                        ForEach(group.entries) { entry in
                            row(entry)
                        }
                    }
                }
            }
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: kind)
        }
        .background(Theme.background)
        .navigationTitle("Health")
        .navigationSubtitle(babies.first { $0.id == profileID }?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add") { route = .new(kind, profileID) }
                    .disabled(model.isReadOnly)
            }
        }
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
    }

    /// Medical: the time, the temperature and other notes, then each medicine in bold.
    /// Vaccine: the vaccines given, then the time.
    private func row(_ entry: LogEntry) -> some View {
        Button {
            route = .edit(entry)
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    if entry.kind == .vaccine {
                        Text(entry.tags.isEmpty ? "No vaccines added" : entry.tags.joined(separator: ", "))
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        Text(Format.time(entry.start))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    } else {
                        Text(Format.time(entry.start))
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        let notes = (entry.temperatureC.map { [Format.temperature($0)] } ?? []) + entry.tags
                        if !notes.isEmpty {
                            Text(notes.joined(separator: ", "))
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                        }
                        ForEach(entry.medications) { dose in
                            Text(dose.dose.isEmpty ? dose.name : "\(dose.name) · \(dose.dose)")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                        }
                    }
                    if !entry.notes.isEmpty {
                        Text(entry.notes)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(2)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
            .background(Theme.surface)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}
