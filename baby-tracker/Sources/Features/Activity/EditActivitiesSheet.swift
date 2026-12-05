import SwiftUI

/// Switch activities on and off. Changes apply on Save; Cancel leaves everything as it was.
struct EditActivitiesSheet: View {
    let parent: Bool
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var picks: Set<TrackedActivity> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(parent
                         ? "Postpartum tracking is only visible to you."
                         : "Turn activities on and off based on what you want to track.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    ActivityToggleList(activities: parent ? TrackedActivity.parent : TrackedActivity.baby, picks: $picks)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle(parent ? "Your Activities" : "Edit Activities")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let scope = Set(parent ? TrackedActivity.parent : TrackedActivity.baby)
                        model.activities = model.activities.subtracting(scope).union(picks.intersection(scope))
                        dismiss()
                    }
                }
            }
        }
        .onAppear { picks = model.activities }
    }
}
