import SwiftUI

/// "Choose your buddy": which Posy sits on Today, or none. Single select grid.
struct BuddyStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        StepScaffold(primaryTitle: "Next", onPrimary: onNext) {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "Choose your buddy", subtitle: "Posy keeps you company on the home screen.")
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(Buddy.allCases) { buddy in
                        BuddyTile(buddy: buddy, isSelected: model.buddy == buddy) {
                            model.buddy = buddy
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: model.buddy)
    }
}
