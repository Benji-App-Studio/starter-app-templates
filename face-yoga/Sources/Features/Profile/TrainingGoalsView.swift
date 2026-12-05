import SwiftUI

/// Training Goals: the goal and the target areas, each opening its picker.
struct TrainingGoalsView: View {
    @Binding var path: NavigationPath

    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                row("Training Goals", model.profile.goal.title) { path.append(ProfileRoute.goalPicker) }
                row("Target Area", model.profile.areas.map(\.title).joined(separator: ", ")) { path.append(ProfileRoute.areaPicker) }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Training Goals")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }

    private func row(_ title: String, _ value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Text(value)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: Theme.Size.optionHeight + Theme.Spacing.xs)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
    }
}
