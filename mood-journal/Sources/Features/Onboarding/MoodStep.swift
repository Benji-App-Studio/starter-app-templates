import SwiftUI

/// The first check-in: "Sam, how do you feel right now?" The picked face grows above the row and the
/// page takes a breath of its colour. It becomes the first card in the journal.
struct MoodStep: View {
    @Environment(AppModel.self) private var model
    @Binding var mood: Int?
    let next: () -> Void

    var body: some View {
        let picked = mood.map(Mood.init(clamping:))
        OnboardingPage(button: OnboardingConfig.continue, isEnabled: mood != nil, centred: true, action: next) {
            OnboardingTitle(title: "\(model.displayName), \(OnboardingConfig.moodTitle)", message: OnboardingConfig.moodBody)
            ZStack {
                MoodWash(color: picked?.color ?? Theme.plum, top: 0.2, bottom: 0.14)
                    .clipShape(.circle)
                Image(picked?.image ?? "pip-wave")
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.section)
                    .id(picked)
                    .transition(MeltTransition())
                    .zIndex(1)
            }
            .frame(width: Theme.Size.photo, height: Theme.Size.photo)
            .animation(Motion.melt, value: mood)
            .accessibilityHidden(true)
            MoodFaces(selected: mood) { mood = $0 }
        }
    }
}
