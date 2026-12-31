import SwiftUI

/// "Mia ⌄" with the age under it. Opens the menu that changes the profile or adds a child.
struct ProfileSwitcher: View {
    let profile: Profile
    let babies: [Baby]
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator

    private var name: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: babies.isEmpty && !model.tracksPostpartum ? AppConfig.name : model.parentTitle
        }
    }

    private var line: String {
        switch profile {
        case .baby(let baby): baby.isBorn ? Format.age(birth: baby.birthDate, isBorn: true, now: model.today) : "On the way"
        case .parent: "Only you see this"
        }
    }

    var body: some View {
        Menu {
            ForEach(babies) { baby in
                choice(baby.name, Format.age(birth: baby.birthDate, isBorn: baby.isBorn, now: model.today), id: baby.id)
            }
            if model.tracksPostpartum {
                choice(model.parentTitle, "Only you see this", id: Profile.parentID)
            }
            Divider()
            Button("Add child", systemImage: "plus") { navigator.sheet = .addChild }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Avatar(profile: profile, size: Theme.Size.badge)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                        Text(name)
                            .font(Theme.Typeface.title)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Image(systemName: "chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                    }
                    .foregroundStyle(Theme.ink)
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(name), \(line). Switch profile")
        .sensoryFeedback(.selection, trigger: profile.id)
    }

    /// A menu row with a check when it is the open profile. The age tells two babies with one name apart.
    private func choice(_ title: String, _ detail: String, id: UUID) -> some View {
        Button {
            model.selectedProfile = id
        } label: {
            Text(title)
            Text(detail)
            if profile.id == id { Image(systemName: "checkmark") }
        }
    }
}
