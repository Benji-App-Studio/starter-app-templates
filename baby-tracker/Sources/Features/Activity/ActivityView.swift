import SwiftData
import SwiftUI

/// The home tab: how the baby is right now, the things logged all day, today's entries, and the rest.
struct ActivityView: View {
    /// How far back the tiles look for the last time.
    private static let recentDays = 3

    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var babies: [Baby]
    @State private var position = ScrollPosition()

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                TrialBanner { navigator.path.append(.trial) }
                if babies.isEmpty && !model.tracksPostpartum {
                    EmptyNote(icon: "icon-family", title: "Who are we tracking?",
                              message: "Add a child to start logging feeds, sleep and diapers again.")
                    PrimaryButton(title: "Add child") { navigator.sheet = .addChild }
                } else {
                    let since = Calendar.current.date(byAdding: .day, value: -Self.recentDays, to: model.today) ?? model.today
                    HomeSections(profile: profile, since: since)
                        .id(profile.id)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollPosition($position)
        .background(Theme.background)
        // The nest comes into view for what is about to be woven in.
        .onChange(of: navigator.landings) { withAnimation(Motion.step) { position.scrollTo(edge: .top) } }
    }
}
