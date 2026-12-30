import SwiftUI

/// Builds the flow for whichever full-screen page is up.
struct MainSheetView: View {
    let sheet: MainSheet

    var body: some View {
        switch sheet {
        case .actions: ActionsSheet()
        case .craving(let overcame): CravingFlow(overcame: overcame)
        case .smoked: SmokedFlow()
        case .memory: MemoryFlow()
        case .post: PostFlow()
        case .breathe: BreatheFlow()
        case .motivation: MotivationView()
        case .substitutes: SubstitutesFlow()
        case .checkIn: CheckInFlow()
        case .checkInHistory: CheckInHistoryView()
        case .challenge(let id): ChallengeFlow(editing: id)
        case .quitDate: QuitDateSheet()
        case .profile: ProfileView()
        case .avatar: AvatarEditor()
        case .settings: SettingsSheet()
        case .paywall: RouterPaywall()
        }
    }
}
