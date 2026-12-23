import SwiftData
import SwiftUI

/// One workout: route, numbers and a delete button. Also the summary right after a workout ends.
struct WorkoutDetailView: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let workout: WorkoutRecord
    var isSummary = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmsDelete = false
    @State private var celebrates = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                if isSummary {
                    Mascot(pose: .trophy, size: Theme.Size.mascotMedium)
                        .opacity(celebrates ? 1 : 0)
                        .scaleEffect(celebrates || reduceMotion ? 1 : 0.9)
                    Text("Nice work!")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                }
                if workout.route.count > 1 {
                    RouteMap(route: workout.route)
                        .frame(height: Theme.Size.map)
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
                    Button(role: .destructive) { confirmsDelete = true } label: {
                        Text("Delete workout")
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle(isSummary ? "" : workout.kind.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(Motion.gated(Motion.step, reduceMotion: reduceMotion)) { celebrates = true }
        }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
        .confirmationDialog("Delete this workout?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                dismiss()
                Task {
                    try? await Task.sleep(for: Motion.dismissDelay)
                    context.delete(workout)
                    try? context.save()
                }
            }
        } message: {
            Text("It can't be brought back.")
        }
    }
}
