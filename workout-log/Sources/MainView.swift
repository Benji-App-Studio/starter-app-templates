import StoreKit
import SwiftUI

/// The app after onboarding: Workout, Home, Ranks, Nutrition and Profile. The live workout covers all
/// of them as a full-screen cover, so the tab bar never shows during a session. Locked Pro features
/// open the paywall as a sheet through `Navigator.showsPaywall`. The App Store rating is asked for here,
/// once, after a finished workout (`AppConfig.reviewAfterWorkouts`).
struct MainView: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        @Bindable var navigator = navigator
        TabView(selection: $navigator.tab) {
            Tab("Workout", systemImage: "dumbbell.fill", value: .workout) {
                WorkoutTabView()
            }
            Tab("Home", systemImage: "house.fill", value: .home) {
                HomeView()
            }
            Tab("Ranks", systemImage: "shield.lefthalf.filled", value: .ranks) {
                RanksView()
            }
            Tab("Nutrition", systemImage: "fork.knife", value: .nutrition) {
                NutritionView()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill", value: .profile) {
                ProfileView()
            }
        }
        .sensoryFeedback(.selection, trigger: navigator.tab)
        .fullScreenCover(isPresented: $navigator.showsWorkout) {
            WorkoutCover()
        }
        .sheet(isPresented: $navigator.showsPaywall) {
            PaywallSheet()
        }
        .task(id: navigator.asksForReview) {
            guard navigator.asksForReview else { return }
            try? await Task.sleep(for: Motion.beforeReview)
            navigator.asksForReview = false
            requestReview()
        }
    }
}
