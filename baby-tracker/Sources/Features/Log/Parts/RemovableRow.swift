import SwiftUI

/// "⊖ Children's ibuprofen      Add dose": one picked item under its Edit row, removable in place.
struct RemovableRow<Trailing: View>: View {
    let title: String
    let remove: () -> Void
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Button(action: remove) {
                Image(systemName: "minus.circle")
                    .font(.title3.weight(.light))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Remove \(title)")
            Text(title)
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.xs)
            trailing
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
    }
}

extension RemovableRow where Trailing == EmptyView {
    init(title: String, remove: @escaping () -> Void) {
        self.init(title: title, remove: remove) { EmptyView() }
    }
}
