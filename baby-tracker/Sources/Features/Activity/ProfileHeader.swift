import SwiftUI

/// Avatar, the profile switcher ("Mia ⌄"), age, and the reminders and more buttons.
struct ProfileHeader: View {
    let profile: Profile
    let babies: [Baby]
    let addChild: () -> Void
    let reminders: () -> Void
    let editActivities: () -> Void
    @Environment(AppModel.self) private var model

    private var name: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: model.parentName.isEmpty ? "You" : model.parentName
        }
    }

    private var subtitle: String {
        switch profile {
        case .baby(let baby): Format.age(birth: baby.birthDate, isBorn: baby.isBorn)
        case .parent: "Postpartum · only visible to you"
        }
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // At the largest sizes the name gets its own line instead of truncating beside the buttons.
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Avatar(profile: profile, size: 48)
                        Spacer()
                        buttons
                    }
                    switcher
                }
            } else {
                HStack(spacing: Theme.Spacing.sm) {
                    Avatar(profile: profile, size: 48)
                    switcher
                    Spacer()
                    buttons
                }
            }
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private var switcher: some View {
        Menu {
            ForEach(babies) { baby in
                Button {
                    model.selectedProfile = baby.id
                } label: {
                    if profile.id == baby.id { Label(baby.name, systemImage: "checkmark") } else { Text(baby.name) }
                }
            }
            if model.tracksPostpartum {
                Button {
                    model.selectedProfile = Profile.parentID
                } label: {
                    let title = model.parentName.isEmpty ? "You" : "\(model.parentName) (you)"
                    if profile.isParent { Label(title, systemImage: "checkmark") } else { Text(title) }
                }
            }
            Divider()
            Button("Add child", systemImage: "plus", action: addChild)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(name)
                        .font(Theme.Typeface.title)
                        .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.bold))
                }
                .foregroundStyle(Theme.ink)
                Text(subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.leading)
            }
            .contentTransition(.opacity)
        }
        .accessibilityLabel("Profile: \(name). Switch profile")
    }

    private var buttons: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HeaderIconButton(symbol: "bell", label: "Reminders", action: reminders)
            Menu {
                Button("Set Reminders", systemImage: "bell", action: reminders)
                Button("Edit Activities", systemImage: "slider.horizontal.3", action: editActivities)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 40, height: 40)
                    .background(Theme.surface, in: .circle)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            }
            .accessibilityLabel("More")
        }
    }
}
