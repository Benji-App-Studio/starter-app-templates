import SwiftUI

/// Six avatars in a grid with the chosen one large on top. Save writes it to the profile, which the
/// header, Profile and the welcome quest all read.
struct AvatarPicker: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var choice = Profile.defaults.avatar

    private static let choices = Array(1...6)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    Image("avatar-\(choice)")
                        .resizable()
                        .scaledToFill()
                        .frame(width: Theme.Size.profileAvatar, height: Theme.Size.profileAvatar, alignment: .top)
                        .background(Theme.raised)
                        .clipShape(.circle)
                        .id(choice)
                        .transition(reduceMotion ? .opacity : Motion.stepTransition(reduceMotion: false))
                        .accessibilityLabel("Avatar \(choice)")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: Theme.Size.profileAvatarChoice), spacing: Theme.Spacing.md)],
                              spacing: Theme.Spacing.md) {
                        ForEach(Self.choices, id: \.self) { number in
                            cell(number)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.lg)
                .animation(Motion.step, value: choice)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ActionDock(title: "Save", isEnabled: choice != model.profile.avatar || model.answer(ProfileKey.avatar) == nil) {
                    model.setAnswer(String(choice), for: ProfileKey.avatar)
                    dismiss()
                }
            }
            .navigationTitle("Your avatar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear { choice = model.profile.avatar }
        .sensoryFeedback(.selection, trigger: choice)
    }

    private func cell(_ number: Int) -> some View {
        let isSelected = number == choice
        return Button {
            choice = number
        } label: {
            Image("avatar-\(number)")
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.profileAvatarChoice, height: Theme.Size.profileAvatarChoice, alignment: .top)
                .background(Theme.raised)
                .clipShape(.circle)
                .overlay {
                    Circle().strokeBorder(isSelected ? Theme.select : Theme.hairline,
                                          lineWidth: isSelected ? Theme.Size.profileRing : Theme.Line.hairline)
                }
                .frame(maxWidth: .infinity)
                .contentShape(.circle)
        }
        .buttonStyle(CardPressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel("Avatar \(number)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
