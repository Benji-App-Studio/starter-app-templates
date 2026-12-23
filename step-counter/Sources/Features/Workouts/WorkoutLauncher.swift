import SwiftUI

/// Setup sheet first, then the live workout full screen once the sheet has gone.
struct WorkoutLauncher: ViewModifier {
    @Environment(Profile.self) private var profile
    @Binding var isPresented: Bool
    @State private var pending: WorkoutPlan?
    @State private var active: WorkoutPlan?

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented, onDismiss: {
                active = pending
                pending = nil
            }) {
                WorkoutSetupSheet { plan in
                    pending = plan
                    isPresented = false
                }
            }
            .fullScreenCover(item: $active) { plan in
                LiveWorkoutView(plan: plan, weightKg: profile.weightKg, strideMeters: profile.strideMeters)
            }
    }
}

extension View {
    func workoutLauncher(isPresented: Binding<Bool>) -> some View {
        modifier(WorkoutLauncher(isPresented: isPresented))
    }
}
