import SwiftUI

struct AppIconView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Pick the icon you want to see on your Home Screen. iOS confirms the change.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                AppIconGrid()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("App icon")
        .navigationBarTitleDisplayMode(.inline)
    }
}
