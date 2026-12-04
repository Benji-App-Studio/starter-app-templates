import SwiftUI

/// The app after onboarding: Workout, Home, Ranks, Nutrition and Profile. The live workout covers all
/// of them as a full-screen cover, so the tab bar never shows during a session. Locked Pro features
/// open the paywall as a sheet through `Navigator.showsPaywall`.
struct MainView: View {
    @Environment(Navigator.self) private var navigator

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
    }
}
