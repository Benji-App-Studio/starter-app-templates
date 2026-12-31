import SwiftUI

/// One page of the feature tour: a big title and the art that shows the feature.
struct FeatureStep: View {
    let step: OnboardingStep

    var body: some View {
        FilledPage {
            Text(OnboardingConfig.featureTitles[step] ?? "")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, Theme.Spacing.sm)
                .racked()
        } content: {
            art
                // Pictures of the app, not text to read.
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .frame(maxWidth: .infinity)
                .racked(2)
        }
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
