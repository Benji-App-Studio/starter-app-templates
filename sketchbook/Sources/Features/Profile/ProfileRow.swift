import SwiftUI

/// The top row in Settings: initials, name and how long you have been drawing.
struct ProfileRow: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Avatar(name: model.profileName, size: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(model.profileName.isEmpty ? "Your profile" : model.profileName)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Drawing since \(model.profileSince.formatted(.dateTime.month(.wide).year()))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}
