import SwiftUI

/// A ringed avatar, the profile switcher ("Mia ⌄" in large serif over today's date), and two small
/// outlined buttons: the day's Summary and "…" (Set Reminders, Edit Activities).
struct ProfileHeader: View {
    let profile: Profile
    let babies: [Baby]
    let addChild: () -> Void
    let summary: () -> Void
    let reminders: () -> Void
    let editActivities: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private var name: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: model.parentName.isEmpty ? "You" : model.parentName
        }
    }

    /// Spoken with the name so VoiceOver still hears the age or the privacy note the date line replaced.
    private var about: String {
        switch profile {
        case .baby(let baby): Format.age(birth: baby.birthDate, isBorn: baby.isBorn)
        case .parent: "Postpartum, only visible to you"
        }
    }

    /// "Due in 4 weeks" for a baby on the way; it takes the place of today's date under the name.
    private var dueText: String? {
        if case .baby(let baby) = profile, !baby.isBorn { return about }
        return nil
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // At the largest sizes the name gets its own line instead of truncating beside the buttons.
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Avatar(profile: profile, size: 56, ringed: true)
                        Spacer()
                        buttons
                    }
                    switcher
                }
            } else {
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    Avatar(profile: profile, size: 64, ringed: true)
                    switcher
                    Spacer(minLength: Theme.Spacing.xs)
                    buttons
                        .alignmentGuide(VerticalAlignment.center) { $0[VerticalAlignment.center] - 14 }
                }
            }
        }
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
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
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(name)
                        .font(Theme.Typeface.display)
                        .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                        .minimumScaleFactor(0.7)
                    Image(systemName: "chevron.down")
                        .font(.subheadline.weight(.regular))
                }
                .foregroundStyle(Theme.ink)
                TimelineView(.everyMinute) { context in
                    Text(dueText ?? context.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .contentTransition(.opacity)
        }
        .accessibilityLabel("Profile: \(name), \(about). Switch profile")
    }

    private var buttons: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            HeaderIconButton(symbol: "list.bullet.rectangle", label: "Summary", action: summary)
            Menu {
                Button("Set Reminders", systemImage: "alarm", action: reminders)
                Button("Edit Activities", systemImage: "pencil", action: editActivities)
            } label: {
                HeaderIconLabel(symbol: "ellipsis")
            }
            .accessibilityLabel("More")
        }
    }
}
