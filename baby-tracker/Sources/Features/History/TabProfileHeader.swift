import SwiftUI

/// The top of History and Trends: avatar, the profile switcher ("Mia ⌄"), today's date, and the tab's own
/// buttons on the right. At the largest text sizes the buttons move under the name.
struct TabProfileHeader<Trailing: View>: View {
    let profile: Profile
    let babies: [Baby]
    @ViewBuilder let trailing: Trailing
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private var name: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: model.parentName.isEmpty ? "You" : model.parentName
        }
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Avatar(profile: profile, size: 56)
                        switcher
                    }
                    trailing
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                    Avatar(profile: profile, size: 56)
                        .frame(maxHeight: .infinity, alignment: .center)
                    switcher
                        .layoutPriority(1)
                    Spacer(minLength: 0)
                    trailing
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.md)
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
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text(name)
                        .font(Theme.Typeface.display)
                        .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                        .minimumScaleFactor(0.55)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Theme.ink)
                Text(Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .fixedSize()
            }
            .contentTransition(.opacity)
        }
        .accessibilityLabel("Profile: \(name). Switch profile")
    }
}
