import SwiftUI

/// "Add event": pick a template or create your own.
struct EventTemplateSheet: View {
    let onPick: (CareEventKind) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SheetHeader(title: "Add event") { dismiss() }
            RowCard(inset: Theme.Size.iconWell + Theme.Spacing.sm) {
                ForEach(CareEventKind.allCases) { kind in
                    Button { onPick(kind) } label: {
                        SettingsRow(title: kind.title, symbol: kind.symbol)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.md)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
