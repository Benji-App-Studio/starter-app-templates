import SwiftUI

/// Theme: system, light or dark, picked from a menu at the end of the row.
struct SettingsAppearanceGroup: View {
    @Environment(AppModel.self) private var model
    @Environment(CloudCurtain.self) private var curtain
    @State private var choice = Appearance.system

    var body: some View {
        SettingsGroup(title: "Appearance") {
            SettingsRowLayout(symbol: "circle.lefthalf.filled", title: "Theme", showsDivider: false) {
                // A menu with its own label, so the value and its symbol end on the same right edge
                // as every other row's value (a menu Picker pads itself inward).
                Menu {
                    Picker("Theme", selection: $choice) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(choice.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
            }
            // The row's title and the menu are one control for VoiceOver.
            .accessibilityRepresentation {
                Picker("Theme", selection: $choice) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
            }
        }
        .onAppear { choice = model.appearance }
        // The whole app changes its colours, so it does that behind cloud.
        .onChange(of: choice) { _, choice in
            guard choice != model.appearance else { return }
            curtain.change { model.appearance = choice }
        }
    }
}
