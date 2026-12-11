import SwiftUI

struct StreakSettingsView: View {
    @Environment(FeedSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Reading \(PracticeDay.linesForADay) lines, or finishing a practice session, counts as a day. Switch this off to read without a count.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                Toggle("Track streak", isOn: $settings.state.tracksStreak)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.success)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.optionRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Streak")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.impact(weight: .light), trigger: settings.state.tracksStreak)
    }
}
