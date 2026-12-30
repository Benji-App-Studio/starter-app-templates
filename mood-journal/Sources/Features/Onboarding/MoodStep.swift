import SwiftUI

/// The first check-in: "Sam, how do you feel right now?" The picked face grows above the row and the
/// page takes a breath of its colour. It becomes the first card in the journal.
struct MoodStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var mood: Int?
    let next: () -> Void

    var body: some View {
        let picked = mood.map(Mood.init(clamping:))
        OnboardingPage(button: OnboardingConfig.continue, isEnabled: mood != nil, centred: true, action: next) {
            OnboardingTitle(title: "\(model.displayName), \(OnboardingConfig.moodTitle)", message: OnboardingConfig.moodBody)
            ZStack {
                Circle()
                    .fill((picked?.color ?? Theme.plum).opacity(0.18))
                Image(picked?.image ?? "pip-wave")
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.section)
                    .id(picked)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.82)))
            }
            .frame(width: Theme.Size.photo, height: Theme.Size.photo)
            .animation(Motion.respecting(reduceMotion, Motion.card), value: mood)
            .accessibilityHidden(true)
            MoodFaces(selected: mood) { mood = $0 }
        }
    }
}
