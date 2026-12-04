import SwiftUI

/// The three pages after the plan that introduce manual meal logging: Kip's line above a phone
/// showing the matching screen.
struct NutritionIntroStep: View {
    let step: OnboardingStep

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                MascotBubble(text: text, pose: pose)
                PhoneFrame {
                    switch step {
                    case .nutritionLog: MealEntryArt()
                    case .nutritionRings: NutritionRingsArt()
                    default: MealListArt()
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
    }

    private var text: String {
        switch step {
        case .nutritionLog: OnboardingConfig.nutritionLog
        case .nutritionRings: OnboardingConfig.nutritionRings
        default: OnboardingConfig.nutritionTrack
        }
    }

    private var pose: MascotPose {
        switch step {
        case .nutritionLog: .think
        case .nutritionRings: .thumbs
        default: .talk
        }
    }
}
