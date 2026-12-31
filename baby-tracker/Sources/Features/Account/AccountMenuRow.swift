import SwiftUI

/// A serif row whose value opens a menu of choices ("Appearance  System").
struct AccountMenuRow<Value: Hashable & Identifiable>: View {
    let title: String
    let options: [Value]
    let label: (Value) -> String
    @Binding var selection: Value

    var body: some View {
        Menu {
            Picker(title, selection: $selection) {
                ForEach(options) { Text(label($0)).tag($0) }
            }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                RowStack {
                    Text(title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                } value: {
                    Text(label(selection))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
