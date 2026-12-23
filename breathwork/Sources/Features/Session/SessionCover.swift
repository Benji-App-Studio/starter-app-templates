import SwiftUI

extension View {
    /// Presents the player full screen for a plan.
    func sessionCover(_ plan: Binding<SessionPlan?>) -> some View {
        modifier(SessionCover(plan: plan))
    }
}

private struct SessionCover: ViewModifier {
    @Binding var plan: SessionPlan?
    @Environment(Profile.self) private var profile

    func body(content: Content) -> some View {
        content.fullScreenCover(item: $plan) { plan in
            SessionView(plan: plan, profile: profile)
        }
    }
}
