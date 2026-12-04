import SwiftUI

/// One page of the feature tour: a big title and the art that shows the feature.
struct FeatureStep: View {
    let step: OnboardingStep

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Text(OnboardingConfig.featureTitles[step] ?? "")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                art
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder private var art: some View {
        switch step {
        case .featureRanks: CrestCluster()
        case .featureBody: RankedBodyArt()
        case .featurePlan: PlanPreviewArt()
        default: AllInOneArt()
        }
    }
}
