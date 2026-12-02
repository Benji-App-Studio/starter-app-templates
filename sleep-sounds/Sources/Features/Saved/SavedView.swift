import SwiftData
import SwiftUI

/// Saved mixes: one tap starts the same night again.
struct SavedView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \SavedMix.createdAt, order: .reverse) private var mixes: [SavedMix]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ScreenTitle(title: "Saved mixes")
                if mixes.isEmpty {
                    EmptyNightView(
                        title: "No saved mixes yet",
                        message: "Build a mix you like, then press the bookmark on the mixer to keep it here.",
                        actionTitle: "Open the mixer"
                    ) { model.tab = .mix }
                    .padding(.top, Theme.Spacing.hero)
                } else {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(mixes) { mix in
                            SavedMixRow(mix: mix)
                            Divider().overlay(Theme.hairline)
                        }
                    }
                    Text("Hold a mix to delete it.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
    }
}
