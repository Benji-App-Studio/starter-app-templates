import SwiftUI

/// Today when habits exist but none is due: the dots mark, one sentence, and a way to add one.
struct NothingDue: View {
    let onAdd: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            DotsMark(filled: 0, size: Theme.Size.emptyMarkSmall)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Nothing is due today. Your habits are back on their next scheduled day.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Add a habit for today", action: onAdd)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
