import SwiftUI

/// The row at the top of every tab: the dog's avatar and name (opens the profile) and an optional
/// pill on the right (Clicker, Calendar).
struct TabHeader<Trailing: View>: View {
    @ViewBuilder var trailing: Trailing

    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button { model.showsProfile = true } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    DogAvatar()
                    Text(model.dog.name)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.muted)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("\(model.dog.name)'s profile")
            .layoutPriority(1)
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}

extension TabHeader where Trailing == EmptyView {
    init() {
        trailing = EmptyView()
    }
}
