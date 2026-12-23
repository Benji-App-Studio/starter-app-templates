import SwiftUI

/// Switch activities on and off, edge to edge in serif rows. Changes apply on Save; Cancel leaves
/// everything as it was.
struct EditActivitiesSheet: View {
    let parent: Bool
    var profileName: String = ""
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var picks: Set<TrackedActivity> = []

    private var activities: [TrackedActivity] { parent ? TrackedActivity.parent : TrackedActivity.baby }

    /// Rows that sit under a family head: the other feeds under Breastfeeding, Milestones under Growth,
    /// Vaccines under Medical.
    private func isNested(_ activity: TrackedActivity) -> Bool {
        [.bottle, .solids, .combo, .milestones, .vaccines].contains(activity)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(parent
                         ? "Postpartum tracking is only visible to you."
                         : "Turn activities on and off based on what you want to track.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.md)
                    CardRule()
                    VStack(spacing: 0) {
                        ForEach(activities) { activity in
                            EditActivityRow(activity: activity, nested: isNested(activity),
                                            isOn: $picks[contains: activity])
                        }
                    }
                    .background(Theme.surface)
                }
            }
            .background(Theme.background)
            .sensoryFeedback(.selection, trigger: picks)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 0) {
                        Text(parent ? "Your Activities" : "Edit Activities")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        if !profileName.isEmpty {
                            Text(profileName)
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let scope = Set(activities)
                        model.activities = model.activities.subtracting(scope).union(picks.intersection(scope))
                        dismiss()
                    }
                }
            }
        }
        .onAppear { picks = model.activities }
    }
}
