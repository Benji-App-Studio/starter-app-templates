import SwiftData
import SwiftUI

/// Money from one envelope into another. Opened on an empty envelope it fills that one; else it takes
/// from it. The notes go across before the sheet closes.
struct MoveSheet: View {
    let from: Category
    let offset: Int

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @Query private var moves: [EnvelopeMove]
    @State private var source: Category?
    @State private var target: Category?
    @State private var text = ""
    @State private var across = 0.0
    @State private var isMoving = false
    @FocusState private var typing: Bool

    private var board: Board {
        Board(categories: categories, entries: entries, moves: moves, period: model.period(offset: offset),
              rules: model.rules, options: model.boardOptions)
    }

    private var amount: Double { Money.parse(text) ?? 0 }

    var body: some View {
        let envelopes = board.envelopes
        let source = envelopes.first { $0.id == source?.id }
        let target = envelopes.first { $0.id == target?.id }
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
                        side(source, title: "From", others: envelopes) { choose($0, asSource: true) }
                        side(target, title: "To", others: envelopes) { choose($0, asSource: false) }
                    }
                    .overlay { flying }
                    BigAmountField(label: "Amount", text: $text, focus: $typing)
                    if let source, source.left > 0 {
                        FlowLayout(spacing: Theme.Spacing.xs, centers: true) {
                            if let target, target.isOver, source.left >= -target.left {
                                Chip(title: "Cover \(model.money(-target.left))", isSelected: false) { text = Money.editable(-target.left, decimals: true) }
                            }
                            Chip(title: "Half", isSelected: false) { text = Money.editable((source.left / 2 * 100).rounded(.down) / 100, decimals: true) }
                            Chip(title: "All of it", isSelected: false) { text = Money.editable(source.left, decimals: true) }
                        }
                    }
                    Text(note(source: source, target: target))
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(amount > (source?.left ?? 0) ? Theme.over : Theme.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.immediately)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Move it", isEnabled: canMove(source, target) && !isMoving, action: move)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.sm)
                    .ground()
            }
            .sheetBar("Move money") { dismiss() }
        }
        .onAppear(perform: load)
        .sensoryFeedback(.impact(weight: .light), trigger: isMoving) { _, new in new && model.haptics }
    }

    private func side(_ envelope: Envelope?, title: String, others: [Envelope], pick: @escaping (Category) -> Void) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            if let envelope {
                EnvelopeCell(envelope: envelope)
                    .id(envelope.id)
            }
            Menu {
                ForEach(others) { other in
                    Button { pick(other.category) } label: {
                        Text("\(other.category.name), \(model.money(other.left))")
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(title)
                    Image(systemName: "chevron.up.chevron.down").imageScale(.small)
                }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accentInk)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                .background(Theme.accentWash, in: .capsule)
            }
            .accessibilityLabel("\(title), \(envelope?.category.name ?? "none")")
        }
        .frame(maxWidth: .infinity)
    }

    /// Three notes on a bow from the left envelope to the right one.
    private var flying: some View {
        GeometryReader { proxy in
            ForEach(0..<3, id: \.self) { index in
                NoteBow(progress: across, delay: Double(index) * 0.14, size: proxy.size)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func load() {
        guard source == nil else { return }
        let envelopes = board.envelopes
        let opened = envelopes.first { $0.id == from.id }
        let fullest = envelopes.filter { $0.id != from.id }.max { $0.left < $1.left }
        if let opened, opened.isEmpty {
            source = fullest?.category
            target = from
            if opened.isOver, let fullest, fullest.left >= -opened.left { text = Money.editable(-opened.left, decimals: true) }
        } else {
            source = from
            target = envelopes.filter { $0.id != from.id }.min { $0.left < $1.left }?.category
        }
        typing = text.isEmpty
    }

    /// Picking the envelope of the other side turns the two around.
    private func choose(_ category: Category, asSource: Bool) {
        if asSource {
            if category.id == target?.id { target = source }
            source = category
        } else {
            if category.id == source?.id { source = target }
            target = category
        }
    }

    private func canMove(_ source: Envelope?, _ target: Envelope?) -> Bool {
        guard let source, let target, source.id != target.id else { return false }
        return amount > 0 && amount <= source.left + 0.004
    }

    private func note(source: Envelope?, target: Envelope?) -> String {
        guard let source, let target else { return "" }
        if source.isEmpty { return "\(source.category.name) is empty. Take it from another envelope." }
        if amount > source.left + 0.004 { return "There is only \(model.money(source.left)) in \(source.category.name)." }
        return "Only for \(model.period(offset: offset).title(now: model.today)). The budgets of \(source.category.name) and \(target.category.name) stay the same."
    }

    private func move() {
        guard let source, let target else { return }
        typing = false
        isMoving = true
        let period = model.period(offset: offset)
        // In the open period it counts from now; in another one from its first day.
        let date = period.contains(model.today) ? Date.now : period.start
        let sum = amount
        Task {
            if !reduceMotion {
                withAnimation(.linear(duration: 0.85)) { across = 1 }
                try? await Task.sleep(for: .milliseconds(450))
            }
            LedgerStore.move(sum, from: source, to: target, date: date, in: context)
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 350 : 950))
            dismiss()
        }
    }
}

/// One note on its way over. Each starts a little later than the one before.
private struct NoteBow: View, Animatable {
    var progress: Double
    let delay: Double
    let size: CGSize
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let part = min(max((progress - delay) / (1 - 0.28), 0), 1)
        let eased = part * part * (3 - 2 * part)
        if part > 0, part < 1 {
            Banknote()
                .frame(width: size.width * 0.3)
                .rotationEffect(.degrees(-10 + 20 * eased))
                .position(x: size.width * (0.24 + 0.52 * eased), y: size.height * 0.3 - sin(eased * .pi) * size.height * 0.34)
                .opacity(min(part * 8, (1 - part) * 8, 1))
        }
    }
}
