import SwiftData
import SwiftUI

/// Every trophy: won ones with their date, the rest greyed with how to win them.
struct TrophiesView: View {
    @Query private var unlocks: [TrophyUnlock]
    @Environment(Celebrations.self) private var celebrations
    /// A trophy still to win, opened to see how.
    @State private var locked: Trophy?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(title: "Trophies", subtitle: "\(unlocks.count) / \(Trophy.allCases.count)")
                Text("Trophies mark the moments that matter on your way. Tap one to see how it's won.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .card(tint: Theme.accentWash)
                EvenGrid(spacing: Theme.Spacing.sm) {
                    ForEach(Trophy.allCases) { trophy in
                        let unlock = unlocks.first { $0.trophyID == trophy.rawValue }
                        Button {
                            open(trophy, wonOn: unlock?.date)
                        } label: {
                            TrophyCell(trophy: trophy, date: unlock?.date)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.background, for: .navigationBar)
        .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        .sheet(item: $locked) { LockedTrophySheet(trophy: $0) }
    }

    /// A won trophy is shown the way it was won, with the picture to share.
    private func open(_ trophy: Trophy, wonOn date: Date?) {
        if let date {
            celebrations.enqueue(.trophy(TrophyWin(trophy: trophy, date: date)))
        } else {
            locked = trophy
        }
    }
}
