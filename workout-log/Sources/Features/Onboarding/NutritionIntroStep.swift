import SwiftUI

/// The three pages after the plan that introduce manual meal logging: Kip's line above a phone
/// showing the matching screen.
struct NutritionIntroStep: View {
    let step: OnboardingStep

    var body: some View {
        QuestionPage(bubble: text, pose: pose) {
            PhoneFrame {
                switch step {
                case .nutritionLog: MealEntryArt()
                case .nutritionRings: NutritionRingsArt()
                default: MealListArt()
                }
            }
            .racked(1)
        }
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
