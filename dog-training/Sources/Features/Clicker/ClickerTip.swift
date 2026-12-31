import SwiftUI

/// "Important tip": charge the clicker before using it in training.
struct ClickerTip: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack {
                Text("Important tip")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Mascot(pose: .clicker, size: Theme.Size.thumb)
            }
            Text("Before training, teach your dog what the click means. Click, then give a treat, ten to twenty times in a row without asking for anything.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Text("Once your dog's ears perk up at the sound, use the click to mark the exact moment they do something right. Every click is followed by a treat.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SceneFootBar { PrimaryButton(title: "Got it") { dismiss() } }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
