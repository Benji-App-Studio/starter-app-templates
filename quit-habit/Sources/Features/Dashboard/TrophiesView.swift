import SwiftData
import SwiftUI

/// Every trophy: won ones with their date, the rest greyed with how to win them.
struct TrophiesView: View {
    @Query private var unlocks: [TrophyUnlock]
    @State private var shown: TrophyShowcase?
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: 2)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Masthead(title: "Trophies", subtitle: "\(unlocks.count) / \(Trophy.allCases.count)")
                Text("Trophies mark the moments that matter on your way. Tap one to see how it's won.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .card(fill: Theme.accentWash)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                    ForEach(Trophy.allCases) { trophy in
                        let unlock = unlocks.first { $0.trophyID == trophy.rawValue }
                        Button {
                            shown = TrophyShowcase(trophy: trophy, date: unlock?.date)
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
        .sheet(item: $shown) { item in
            TrophyDetailSheet(showcase: item)
        }
    }
}
