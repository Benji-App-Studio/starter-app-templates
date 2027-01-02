import SwiftUI

/// What you hear, feel and see while you breathe. Changes count at once, also in a running session.
struct SoundSheet: View {
    var onSoundscapeChange: () -> Void = {}
    @Environment(Profile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var profile = profile
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    Text("Sound and light").font(Theme.Typeface.title).accessibilityAddTraits(.isHeader)
                    Spacer()
                    SheetCloseButton { dismiss() }
                }
                SoundChoices()
                CardGroup(title: "The light in the room") {
                    ChoiceRow(options: Backdrop.allCases, title: \.title, selection: $profile.backdrop)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .foregroundStyle(Theme.ink)
        .onChange(of: profile.soundscape) { onSoundscapeChange() }
        .presentationDetents([.fraction(0.74), .large])
        .presentationBackground(Theme.page)
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.pageTypeLimit)
    }
}
