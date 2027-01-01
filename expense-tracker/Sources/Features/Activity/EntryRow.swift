import SwiftData
import SwiftUI

/// An entry: what it was for, which account, the amount. A bill that is not paid yet has a ring to tick.
struct EntryRow: View {
    let entry: Entry
    /// On pages that are not sorted into days.
    var showsDate = false
    /// On the page of an account: a transfer then says whether money came in or went out.
    var account: Account?
    let open: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmsDelete = false

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Button(action: open) { label }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .combine)
                .accessibilityHint("Opens the entry")
            if !entry.paid {
                Button(action: togglePaid) {
                    Image(systemName: "circle")
                        .font(.system(size: 22, weight: .light))
                        .foregroundStyle(Theme.accentInk)
                        .frame(width: 36, height: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(depth: 0.85))
                .accessibilityLabel("Mark \(entry.title) as paid")
                .transition(reduceMotion ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
                .padding(.trailing, -6)
            }
        }
        .contextMenu {
            Button("Change", systemImage: "pencil", action: open)
            Button(entry.paid ? "Mark as not paid" : "Mark as paid", systemImage: entry.paid ? "circle" : "checkmark.circle", action: togglePaid)
            Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
        }
        .deleteEntryAlert(entry, isPresented: $confirmsDelete)
        .sensoryFeedback(.impact(weight: .light), trigger: entry.paid) { _, _ in model.haptics }
    }

    private var label: some View {
        let stacks = typeSize.isAccessibilitySize
        let layout = stacks
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        return HStack(spacing: Theme.Spacing.sm) {
            if entry.kind == .transfer {
                CategoryDisc(symbol: EntryKind.transfer.symbol, colorIndex: 5)
            } else {
                CategoryDisc(symbol: entry.category?.symbol ?? "tag", colorIndex: entry.category?.colorIndex ?? 7)
            }
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                        .accessibilityLabel(title.replacing(" → ", with: " to "))
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text(subtitle).accessibilityLabel(subtitle.replacing(" → ", with: " to "))
                        if entry.repeatRule != .never {
                            Image(systemName: "repeat").accessibilityLabel("Repeats")
                        }
                    }
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                }
                if !stacks { Spacer(minLength: Theme.Spacing.xs) }
                Text(amountText)
                    .font(Theme.Typeface.amount)
                    .foregroundStyle(entry.kind == .income || comesIn ? Theme.positive : entry.kind == .transfer && account == nil ? Theme.secondary : Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .layoutPriority(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, stacks ? Theme.Spacing.xs : 0)
        .frame(minHeight: 60)
        .contentShape(.rect)
    }

    private func togglePaid() {
        withAnimation(Motion.unlessReduced(Motion.quick, reduceMotion)) { entry.paid.toggle() }
        try? context.save()
    }

    private var comesIn: Bool { account != nil && entry.kind == .transfer && entry.toAccount?.id == account?.id }

    private var title: String {
        guard account != nil, entry.kind == .transfer, entry.note.isEmpty else { return entry.title }
        return comesIn ? "From \(entry.account?.name ?? Entry.goneAccount)" : "To \(entry.toAccount?.name ?? Entry.goneAccount)"
    }

    private var subtitle: String {
        var parts: [String] = []
        if showsDate { parts.append(entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) }
        if !entry.paid { parts.append("Not paid") }
        if entry.kind == .transfer {
            if !entry.note.isEmpty, account == nil {
                parts.append("\(entry.account?.name ?? Entry.goneAccount) → \(entry.toAccount?.name ?? Entry.goneAccount)")
            } else if parts.isEmpty {
                parts.append("Transfer")
            }
        } else {
            if !entry.note.isEmpty, let category = entry.category?.name { parts.append(category) }
            if !showsDate { parts.append(entry.account?.name ?? Entry.goneAccount) }
        }
        return parts.joined(separator: " · ")
    }

    private var amountText: String {
        switch entry.kind {
        case .income: model.money(entry.amount, signed: true)
        case .expense: model.money(-entry.amount)
        case .transfer: account == nil ? model.money(entry.amount) : comesIn ? model.money(entry.amount, signed: true) : model.money(-entry.amount)
        }
    }
}
