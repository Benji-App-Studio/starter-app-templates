import SwiftUI

/// Last 7 days: the muscle groups trained this past week lit on the body map, and a dot per day.
struct LastSevenDaysCard: View {
    let trained: Set<MuscleGroup>
    let days: [(day: Date, trained: Bool)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("Last 7 days", systemImage: "calendar")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            BodyMap(height: Theme.Size.profileBodyMap) { trained.contains($0) ? Theme.select : Theme.bodyBase }
                .frame(maxWidth: .infinity)
                .accessibilityLabel(trained.isEmpty ? "No muscle groups trained this week"
                    : "Trained " + trained.map(\.rawValue).sorted().formatted(.list(type: .and)))
            ProfileDayStrip(days: days, tint: Theme.select)
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
    }
}
