import SwiftUI

/// Profile: pick one of the bundled avatars, change the nickname, and open Training Goals.
struct EditProfileView: View {
    @Binding var path: NavigationPath

    @Environment(AppModel.self) private var model
    @State private var name = ""

    private static let limit = 24
    private let columns = [GridItem(.adaptive(minimum: 72), spacing: Theme.Spacing.sm)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Avatar").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        ForEach(Array(Art.avatars.enumerated()), id: \.element) { index, art in
                            let isSelected = model.avatar == art
                            Button { model.avatar = art } label: {
                                ArtCircle(name: art, size: Theme.Size.avatar, tint: .peach)
                                    .padding(Theme.Spacing.xxs)
                                    .overlay { Circle().strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected + 1) }
                                    .animation(Motion.quick, value: isSelected)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Avatar \(index + 1)")
                            .accessibilityAddTraits(isSelected ? .isSelected : [])
                        }
                    }
                }
                .card()
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Nickname").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                    TextField("Your name", text: $name)
                        .font(Theme.Typeface.body)
                        .textContentType(.givenName)
                        .submitLabel(.done)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                }
                .card()
                MenuGroup {
                    MenuRow(title: "Training Goals", symbol: "target") { path.append(ProfileRoute.goals) }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background)
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.selection, trigger: model.avatar)
        .onAppear { name = model.answer(Profile.Key.name) ?? "" }
        .onChange(of: name) { _, value in
            if value.count > Self.limit { name = String(value.prefix(Self.limit)) }
            let trimmed = name.trimmingCharacters(in: .whitespaces)
            model.setAnswer(trimmed.isEmpty ? nil : trimmed, for: Profile.Key.name)
        }
    }
}
