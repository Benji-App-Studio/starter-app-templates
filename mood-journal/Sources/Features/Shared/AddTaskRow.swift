import SwiftUI

/// The "Add Task" row that closes a routine list: a card like a task row with a green plus tile.
struct AddTaskRow: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus")
                    .font(.system(.callout, weight: .bold))
                    .foregroundStyle(Theme.success)
                    .frame(width: Theme.Size.taskIcon, height: Theme.Size.taskIcon)
                    .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.small - 3))
                Text("Add Task")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.taskRow)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
