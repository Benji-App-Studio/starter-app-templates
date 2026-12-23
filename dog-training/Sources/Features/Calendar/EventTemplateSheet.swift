import SwiftUI

/// "Add event": pick a template or create your own.
struct EventTemplateSheet: View {
    let onPick: (CareEventKind) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SheetHeader(title: "Add event") { dismiss() }
            ForEach(CareEventKind.allCases) { kind in
                Button { onPick(kind) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: kind.symbol)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.accentSoft, in: .circle)
                        Text(kind.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    .contentShape(.rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
