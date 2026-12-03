import SwiftUI

/// Profile: the header, then Weight or Nutrition.
struct ProfileView: View {
    @State private var section = ProfileSection.weight
    @State private var showsSettings = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                ProfileHeader { showsSettings = true }
                    .background(Theme.mint)
                Picker("Section", selection: $section) {
                    ForEach(ProfileSection.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Theme.Spacing.gutter)
                Group {
                    switch section {
                    case .weight: WeightSection()
                    case .nutrition: NutritionSection()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.bottom, Theme.Spacing.lg)
        }
        .background(alignment: .top) { Theme.mint.frame(height: 200).ignoresSafeArea() }
        .background(Theme.card.ignoresSafeArea())
        .sheet(isPresented: $showsSettings) { SettingsView() }
    }
}
