import SwiftUI

/// When the phone reminds. Three times are free; any other time is Pro.
struct AlertsCard: View {
    @Binding var draft: TaskDraft
    /// Alerts it already had stay usable without Pro.
    let had: [TaskAlert]
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model

    private static let more = [10, 15, 30, 60, 120, 1440]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Reminds you").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            AlertPermission(isOn: !draft.alerts.isEmpty) {
                FlowLayout {
                    ForEach(choices) { alert in
                        let locked = !model.entitled && !TaskAlert.defaults.contains(alert) && !had.contains(alert)
                        ChoiceChip(title: alert.title, isSelected: draft.alerts.contains(alert), color: draft.color.color, locked: locked) {
                            if locked { onLocked() } else if let index = draft.alerts.firstIndex(of: alert) {
                                draft.alerts.remove(at: index)
                            } else {
                                draft.alerts.append(alert)
                            }
                        }
                    }
                }
            }
        }
        .card()
    }

    private var choices: [TaskAlert] {
        let list = TaskAlert.defaults + Self.more.map { TaskAlert.before(minutes: $0) }
        return list + Set(had + draft.alerts).subtracting(list).sorted()
    }
}
