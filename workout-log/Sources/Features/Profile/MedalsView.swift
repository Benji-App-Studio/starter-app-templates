import SwiftData
import SwiftUI

/// Medals: earned ones first in gold, the rest dimmed with how far along you are.
struct MedalsView: View {
    @Environment(AppModel.self) private var model
    @Query private var workouts: [Workout]
    @Query private var meals: [Meal]
    @Query private var weighIns: [BodyWeightEntry]

    var body: some View {
        let medals = MedalMath.medals(workouts: workouts, meals: meals, weighIns: weighIns, units: model.units)
        let earned = medals.filter(\.isEarned)
        let locked = medals.filter { !$0.isEarned }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MascotBubble(
                    text: earned.isEmpty ? "Finish your first workout and your first medal lands here."
                        : "\(earned.count) of \(medals.count) medals. Shiny.",
                    pose: earned.isEmpty ? .talk : .cheer
                )
                if !earned.isEmpty { grid("Earned", earned) }
                if !locked.isEmpty { grid("Still to earn", locked) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Medals")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func grid(_ title: String, _ medals: [Medal]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top), count: 3),
                      spacing: Theme.Spacing.sm) {
                ForEach(medals) { MedalCell(medal: $0) }
            }
        }
    }
}
