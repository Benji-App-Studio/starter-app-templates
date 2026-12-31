import SwiftUI

/// A routine on the Tracker: its name and sets, the first exercises with their set counts, START,
/// and a menu to edit, duplicate or delete it (delete asks first).
struct RoutineCard: View {
    let routine: Routine
    let index: ExerciseIndex
    let onStart: () -> Void
    let onEdit: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void

    @State private var confirmsDelete = false

    private static let shown = 3

    var body: some View {
        if !routine.isDeleted, routine.modelContext != nil {
            card
        }
    }

    private var card: some View {
        let entries = routine.orderedEntries
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(routine.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text("\(Formats.count(entries.count, "exercise")) · \(Formats.count(routine.setCount, "set"))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Menu {
                    Button("Edit", systemImage: "pencil", action: onEdit)
                    Button("Duplicate", systemImage: "plus.square.on.square", action: onDuplicate)
                    Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } label: {
                    Label("\(routine.name) options", systemImage: "ellipsis")
                        .labelStyle(.iconOnly)
                        .font(Theme.Icon.bar)
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .confirmationDialog("Delete “\(routine.name)”?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete routine", role: .destructive, action: onDelete)
                    Button("Keep it", role: .cancel) {}
                } message: {
                    Text("Past workouts logged from it stay in your history.")
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(entries.prefix(Self.shown)) { entry in
                    let info = index.info(entry.exerciseID)
                    HStack(spacing: Theme.Spacing.sm) {
                        ExerciseIcon(muscle: info.muscle, name: info.name, size: Theme.Size.iconCell)
                        Text(info.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(Formats.count(entry.targetSets, "set"))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
                if entries.count > Self.shown {
                    Text("and \(entries.count - Self.shown) more")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            PrimaryButton(title: "Start", systemImage: "play.fill", isEnabled: !entries.isEmpty, action: onStart)
                .accessibilityLabel("Start \(routine.name)")
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
    }
}
