import SwiftUI

/// A row of a Settings table: the symbol column, the title and its quiet line, whatever sits on the
/// right (a value or nothing), and a chevron when the row opens something.
struct SettingsRow<Trailing: View>: View {
    let title: String
    var detail: String?
    let symbol: String
    var isDestructive = false
    var showsChevron = false
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            SettingsLabel(title: title, detail: detail, symbol: symbol, isDestructive: isDestructive)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .contentShape(.rect)
    }
}

extension SettingsRow where Trailing == EmptyView {
    /// A row with nothing on the right but the chevron (on by default: most such rows open something).
    init(title: String, detail: String? = nil, symbol: String, isDestructive: Bool = false, showsChevron: Bool = true) {
        self.init(title: title, detail: detail, symbol: symbol, isDestructive: isDestructive, showsChevron: showsChevron) {
            EmptyView()
        }
    }
}
