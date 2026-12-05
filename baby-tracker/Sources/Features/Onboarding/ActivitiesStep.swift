import SwiftUI

/// The baby or parent activity switches, writing straight to the family's settings.
struct ActivitiesStep: View {
    let title: String
    let subtitle: String
    let activities: [TrackedActivity]
    let next: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        QuestionLayout(title: title, subtitle: subtitle,
                       isEnabled: activities.contains { model.isOn($0) }, action: next) {
            ActivityToggleList(activities: activities, picks: $model.activities)
        }
    }
}
