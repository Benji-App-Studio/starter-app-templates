import SwiftUI

/// "Your Routine" on Home: a soft band with the week, the chosen day's first three tasks, Add Task
/// and See All. Picking another day changes the band in place; future days show their plan greyed.
struct RoutineCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let today: Date
    let routine: (Date) -> RoutineDay
    let run: (RoutineEntry) -> Void
    let addTask: () -> Void
    let openDay: (Date) -> Void
    /// The day picked in the strip; nil follows today, also over midnight.
    @State private var picked: Date?

    private let preview = 3

    var body: some View {
        let selected = picked ?? today
        let day = routine(selected)
        let isFuture = selected > today
        let isToday = selected == today
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            let headerLayout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                : AnyLayout(HStackLayout(alignment: .center))
            headerLayout {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Routine")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle(day, isToday: isToday, isFuture: isFuture))
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.ink.opacity(0.8))
                        .contentTransition(.numericText())
                }
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                    Image("art-sunrise")
                        .resizable()
                        .scaledToFit()
                        .frame(height: Theme.Size.routineArtInline)
                        .accessibilityHidden(true)
                }
                Button(action: addTask) {
                    Label("Add Task", systemImage: "plus.circle.fill")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.pill)
                        .background(Theme.accent.opacity(0.12), in: .capsule)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            WeekStrip(selected: selected, progress: { routine($0).progress }) {
                picked = DayMath.start($0)
            }
            .padding(.bottom, Theme.Spacing.xxs)
            VStack(spacing: Theme.Spacing.xs + 2) {
                ForEach(day.entries.prefix(preview)) { entry in
                    Button { isToday ? run(entry) : openDay(selected) } label: {
                        TaskRow(entry: entry, isFuture: isFuture)
                    }
                    .buttonStyle(PressStyle())
                    .disabled(isFuture)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                if day.entries.count <= preview {
                    AddTaskRow(action: addTask)
                } else {
                    Button { openDay(selected) } label: {
                        Text("See All")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.lg)
        .background {
            LinearGradient(colors: [Theme.Tint.sun.opacity(0.55), Theme.plumTint.opacity(0.35)],
                           startPoint: .top, endPoint: .bottom)
        }
        .onChange(of: today) { picked = nil }
        .animation(Motion.quick, value: selected)
        .animation(Motion.quick, value: day.left)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: day.left) { old, new in new < old }
    }

    private func subtitle(_ day: RoutineDay, isToday: Bool, isFuture: Bool) -> String {
        let count = day.entries.count
        if isFuture { return count == 1 ? "1 task planned" : "\(count) tasks planned" }
        if count == 0 { return isToday ? "Nothing planned yet" : "Nothing planned" }
        if day.left == 0 { return isToday ? "All done for today" : "All done" }
        let suffix = isToday ? " today" : ""
        return day.left == 1 ? "1 task left\(suffix)" : "\(day.left) tasks left\(suffix)"
    }
}
