import SwiftUI

/// The sky behind the flower, light or dark, and Posy on the sill.
struct LookView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        SheetPage(title: "Look") {
            Card(spacing: Theme.Spacing.sm) {
                CardTitle("Sky")
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(HomeTheme.allCases) { theme in
                        Button { withAnimation(Motion.quick) { model.homeTheme = theme } } label: { SkyTile(theme: theme, isOn: model.homeTheme == theme) }
                            .buttonStyle(SinkStyle())
                            .accessibilityLabel(theme.title)
                            .accessibilityAddTraits(model.homeTheme == theme ? .isSelected : [])
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            RowCard {
                FormRow(title: "Light or dark") {
                    Picker("Light or dark", selection: $model.appearance) { ForEach(Appearance.allCases) { Text($0.title).tag($0) } }.rowMenu()
                }
                RowLine()
                Toggle("Posy on the windowsill", isOn: $model.showsPosy).frame(minHeight: Theme.Size.row)
            }
            .font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
        }
        .tint(Theme.accentInk)
        .sensoryFeedback(.selection, trigger: model.homeTheme)
    }
}

private struct SkyTile: View {
    let theme: HomeTheme
    let isOn: Bool
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { box in
                // The real scene, made small.
                let layout = SillLayout(size: CGSize(width: box.size.width * 2.6, height: box.size.height * 2.6), top: 22)
                ZStack(alignment: .topLeading) {
                    SkyView(theme: theme, layout: layout)
                    PlantDrawing(part: .pot, layout: layout, growth: 1, isDark: scheme == .dark)
                    PlantDrawing(part: .plant, layout: layout, growth: 1, isDark: scheme == .dark)
                    FlowerDrawing(petals: ReadView.cycle, palette: .living(accent: scheme == .dark ? AppConfig.accentDark : AppConfig.accentLight, isDark: scheme == .dark), open: 28, place: .init(center: layout.center, radius: layout.radius))
                }
                .frame(width: layout.size.width, height: layout.size.height)
                .scaleEffect(1 / 2.6, anchor: .topLeading)
            }
            .frame(height: 136)
            .clipShape(.rect(cornerRadius: 18))
            .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(isOn ? Theme.accentInk : Theme.line, lineWidth: isOn ? 3 : 1) }
            Text(theme.title).font(Theme.Typeface.note.weight(isOn ? .semibold : .regular)).foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity)
    }
}
