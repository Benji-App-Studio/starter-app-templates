import SwiftUI

/// The view behind each sheet of the main screen.
struct SheetView: View {
    let sheet: AppSheet
    let profile: Profile
    @Environment(AppModel.self) private var model

    var body: some View {
        switch sheet {
        case .log(let route): LogSheet(draft: route.draft)
        case .summary: SummarySheet(profileID: profile.id)
        case .activities: EditActivitiesSheet(parent: profile.isParent)
        case .filters: HistoryFilterSheet(isParent: profile.isParent)
        case .addChild: ChildEditor(baby: nil)
        case .plans: PlansView()
        case .trialStarted: TrialStartedSheet()
        case .arrival(let baby): ArrivalSheet(baby: baby)
        case .child(let baby): ChildEditor(baby: baby)
        case .parent: ParentEditor(model: model)
        }
    }
}
