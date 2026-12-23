import SwiftUI

/// How to Use: the basics, every tool, and the Start Here journal.
struct HowToView: View {
    /// Nil when there is no canvas to open from here, e.g. inside Settings.
    var onOpenTutorial: (() -> Void)?
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                Toggle("Show Start Here on Home", isOn: $model.showsStartHere)
                    .tint(Theme.accent)
                if let onOpenTutorial {
                    Button("Open Start Here", systemImage: "book.pages.fill", action: onOpenTutorial)
                        .labelStyle(SettingsIconLabelStyle())
                }
            } footer: {
                Text("Start Here is a short journal that shows the basics on its pages.")
            }
            Section("Basics") {
                ForEach(HowToConfig.basics) { topic in
                    row(topic) {
                        Image(systemName: topic.symbol)
                            // A fixed size: the glyph has to stay inside its disc at every text size.
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: 32, height: 32)
                            .background(Theme.accent, in: .circle)
                    }
                }
            }
            Section("Tools") {
                ForEach(DrawingTool.allCases) { tool in
                    let topic = HowToConfig.tools.first { $0.id == tool.rawValue }
                    if let topic {
                        row(topic) {
                            ToolGlyph(tool: tool, color: Color(hex: 0x2F6FA8))
                                .frame(width: 16, height: 42)
                                .padding(4)
                                .background(Theme.studio, in: .rect(cornerRadius: Theme.Radius.small))
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .foregroundStyle(Theme.ink)
        .navigationTitle("How to Use")
    }

    private func row(_ topic: HowToTopic, @ViewBuilder icon: () -> some View) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            icon()
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(topic.title)
                    .font(Theme.Typeface.headline)
                Text(topic.body)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
