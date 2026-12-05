import SwiftData
import SwiftUI

/// One workout: route, numbers and a delete button. Also the summary right after a workout ends.
struct WorkoutDetailView: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let workout: WorkoutRecord
    var isSummary = false
    @State private var confirmsDelete = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                if isSummary {
                    Mascot(pose: .trophy, size: 140)
                    Text("Nice work!")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                }
                if workout.route.count > 1 {
                    RouteMap(route: workout.route)
                        .frame(height: 240)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                }
                Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                    GridRow {
                        LiveStat(title: "Time", value: Formats.clock(workout.duration))
                        LiveStat(title: "Distance", value: Formats.distance(workout.distance, units: profile.units, digits: 2),
                                 unit: profile.units.distanceSymbol)
                    }
                    GridRow {
                        LiveStat(title: "Steps", value: workout.steps.formatted())
                        LiveStat(title: "Calories", value: workout.calories.formatted(), unit: "kcal")
                    }
                    GridRow {
                        LiveStat(title: "Pace", value: Formats.pace(secondsPerKm: workout.paceSecondsPerKm, units: profile.units),
                                 unit: "/\(profile.units.distanceSymbol)")
                        LiveStat(title: "Started", value: workout.start.formatted(date: .omitted, time: .shortened))
                    }
                }
                if !isSummary {
                    Button("Delete workout", role: .destructive) { confirmsDelete = true }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tap)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle(isSummary ? "" : workout.kind.title)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete this workout?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                dismiss()
                Task {
                    try? await Task.sleep(for: .milliseconds(350))
                    context.delete(workout)
                    try? context.save()
                }
            }
        } message: {
            Text("It can't be brought back.")
        }
    }
}
