import SwiftUI

/// The view behind each pushed page.
struct PageView: View {
    let page: Page
    let profile: Profile

    var body: some View {
        switch page {
        case .growth(let metric): GrowthChartView(metric: metric, profileID: profile.id)
        case .milestones: MilestonesView(profile: profile)
        case .health(let kind): HealthListView(kind: kind, profileID: profile.id)
        case .metric(let metric): MetricDetailView(metric: metric, profile: profile)
        case .guide(let guide): GuideArticleView(guide: guide)
        case .trial: TrialDetailsView()
        case .reminders: RemindersView()
        case .settings: SettingsView()
        case .subscription: AccountSubscriptionView()
        case .help: HelpView()
        case .advanced: AdvancedSettingsView()
        }
    }
}
