import SwiftData
import SwiftUI

/// A transaction: category disc, name with the account under it, the amount, and the paid check.
struct EntryRow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    let entry: Entry
    let open: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.sm) {
                    if entry.kind == .transfer {
                        CategoryDisc(symbol: EntryKind.transfer.symbol, colorIndex: 5)
                    } else {
                        CategoryDisc(symbol: entry.category?.symbol ?? "tag", colorIndex: entry.category?.colorIndex ?? 7)
                    }
                    let stacks = typeSize.isAccessibilitySize
                    let layout = stacks
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                        : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                    layout {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(stacks ? 2 : 1)
                            HStack(spacing: Theme.Spacing.xxs) {
                                Text(subtitle)
                                if entry.repeatRule != .never {
                                    Image(systemName: "repeat")
                                        .accessibilityLabel("Repeats \(entry.repeatRule.title.lowercased())")
                                }
                            }
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                        }
                        if !stacks { Spacer(minLength: Theme.Spacing.xs) }
                        Text(amountText)
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(amountColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)

            Button {
                entry.paid.toggle()
                try? context.save()
            } label: {
                CheckCircle(isOn: entry.paid, color: Theme.ink.opacity(0.7))
                    .frame(width: 32, height: Theme.Size.hit)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(entry.paid ? "Paid" : "Not paid")
            .accessibilityHint("Toggles paid")
            .sensoryFeedback(.impact(weight: .light), trigger: entry.paid) { _, _ in model.haptics }
        }
        .contextMenu {
            Button("Edit", systemImage: "pencil", action: open)
            Button("Delete", systemImage: "trash", role: .destructive) {
                LedgerStore.stopRepeating(entry, in: context)
                context.delete(entry)
                try? context.save()
            }
        }
    }

    private var subtitle: String {
        if entry.kind == .transfer {
            return "\(entry.account?.name ?? "No account") → \(entry.toAccount?.name ?? "No account")"
        }
        var parts: [String] = []
        if !entry.note.isEmpty, let category = entry.category?.name { parts.append(category) }
        parts.append(entry.account?.name ?? "No account")
        return parts.joined(separator: " · ")
    }

    private var amountText: String {
        switch entry.kind {
        case .income: model.money(entry.amount, signed: true)
        case .expense: model.money(-entry.amount)
        case .transfer: model.money(entry.amount)
        }
    }

    private var amountColor: Color {
        switch entry.kind {
        case .income: Theme.positive
        case .expense: Theme.ink
        case .transfer: Theme.secondary
        }
    }
}
