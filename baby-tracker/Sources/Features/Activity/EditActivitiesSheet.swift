import SwiftUI

/// Switch activities on and off. A switch works at once, and nothing that was logged is lost.
struct EditActivitiesSheet: View {
    let parent: Bool
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            SheetHeader(title: "Activities", symbol: "xmark", label: "Close", action: { dismiss() }) { EmptyView() }
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    ActivitySwitches(activities: parent ? TrackedActivity.parent : TrackedActivity.baby, picks: $model.activities)
                    AccountFootnote(text: parent ? "Only you see these. Entries stay when you switch one off."
                                                 : "Entries stay when you switch one off, and come back with it.")
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
        }
        .background(Theme.background)
    }
}
