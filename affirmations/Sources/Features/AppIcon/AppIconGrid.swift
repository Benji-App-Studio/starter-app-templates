import SwiftUI

/// Three icons to a row. Tapping one changes the Home Screen icon at once; iOS confirms with its
/// own alert.
struct AppIconGrid: View {
    @Environment(FeedSettings.self) private var settings
    @State private var failed: Notice?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xl), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.xl) {
            ForEach(AppIconOption.all) { option in
                let isSelected = settings.state.iconName == option.setName
                Button { pick(option) } label: {
                    Image(option.preview)
                        .resizable()
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .padding(isSelected ? 5 : 0)
                        .background {
                            RoundedRectangle(cornerRadius: Theme.Radius.card + 5)
                                .fill(Theme.surface.opacity(isSelected ? 0.9 : 0))
                                .strokeBorder(Theme.action.opacity(isSelected ? 0.9 : 0), lineWidth: 1.5)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.card)
                                .strokeBorder(Theme.hairline, lineWidth: isSelected ? 0 : 1)
                                .padding(isSelected ? 5 : 0)
                        }
                        .overlay(alignment: .topTrailing) {
                            SelectionMark(isSelected: isSelected)
                                .opacity(isSelected ? 1 : 0)
                                .offset(x: 6, y: -6)
                        }
                        .shadow(color: .black.opacity(isSelected ? 0.16 : 0.06), radius: isSelected ? 10 : 4, y: 3)
                }
                .buttonStyle(PressStyle())
                .animation(Motion.quick, value: isSelected)
                .accessibilityLabel("\(option.title) icon")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: settings.state.iconName)
        .noticeAlert($failed)
    }

    private func pick(_ option: AppIconOption) {
        guard settings.state.iconName != option.setName else { return }
        let previous = settings.state.iconName
        settings.state.iconName = option.setName
        Task {
            do {
                try await UIApplication.shared.setAlternateIconName(option.setName)
            } catch {
                settings.state.iconName = previous
                failed = Notice(title: "Icon not changed", message: "iOS could not switch the icon. Try again in a moment.")
            }
        }
    }
}
