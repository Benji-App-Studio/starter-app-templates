import SwiftData
import SwiftUI

/// The first look at a new period: its name writes itself, every envelope is filled again, and what
/// was left in the last one can go into savings.
struct NewPeriodPage: View {
    let done: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @Query private var moves: [EnvelopeMove]
    @Query(sort: \Account.order) private var accounts: [Account]
    @State private var written = 0.0
    @State private var target: Account?
    @State private var saved = false

    private func board(_ offset: Int) -> Board {
        Board(categories: categories, entries: entries, moves: moves, period: model.period(offset: offset),
              rules: model.rules, options: model.boardOptions)
    }

    private var savings: [Account] { accounts.filter { $0.type.group == .savings } }
    private var spending: Account? {
        accounts.first { $0.id.uuidString == model.defaultAccountID && $0.type.group == .spending } ?? accounts.first { $0.type.group == .spending }
    }

    var body: some View {
        let now = board(0)
        let before = board(-1)
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    title(now.period)
                    Text("Every envelope is filled again.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .padding(.top, Theme.Spacing.xxl)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: now.envelopes.count > 6 ? 4 : 3), spacing: Theme.Spacing.md) {
                    ForEach(Array(now.envelopes.enumerated()), id: \.element.id) { index, envelope in
                        FillingEnvelope(envelope: envelope, delay: 0.7 + Double(index) * 0.09)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                if before.spent > 0 { leftover(before) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Open the envelopes", action: done)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.sm)
                .ground()
        }
        .clockGround()
        .paperBackground()
        .onAppear {
            target = savings.first
            guard !reduceMotion else { written = 1; return }
            withAnimation(.easeInOut(duration: 1.1).delay(0.35)) { written = 1 }
        }
        .sensoryFeedback(.success, trigger: saved) { _, _ in model.haptics }
    }

    /// A month is written by hand, from left to right. A span of days is printed.
    @ViewBuilder
    private func title(_ period: Period) -> some View {
        let isMonth = period.frequency == .month && Calendar.current.component(.day, from: period.start) == 1
        Text(period.title(now: model.today))
            .font(isMonth ? Theme.Typeface.script : Theme.Typeface.title)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, isMonth ? 24 : 0)
            .padding(.vertical, isMonth ? 14 : 0)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .mask { WrittenMask(progress: written) }
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func leftover(_ before: Board) -> some View {
        let last = model.frequency.lastOne
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if before.left < -0.004 {
                GroupTitle("\(model.money(-before.left)) too much")
                line(model.carryOver ? "That went out \(last). It is taken from the money of \(model.frequency.thisOne)."
                     : "That went out \(last). You start again from full envelopes.")
            } else if before.left < 0.005 {
                GroupTitle("Nothing was left over")
                line("You used all of it \(last).")
            } else {
                GroupTitle("\(model.money(before.left)) was left over")
                if model.carryOver {
                    line("It stays in your envelopes.")
                } else if saved, let target {
                    line("It is in \(target.name) now.")
                } else if let target, spending != nil {
                    line("That is from \(last). Put it where it stays.")
                    if savings.count > 1 {
                        FlowLayout(spacing: Theme.Spacing.xs) {
                            ForEach(savings) { account in
                                Chip(title: account.name, isSelected: target.id == account.id) { self.target = account }
                            }
                        }
                    }
                    WashButton(title: "Put it in \(target.name)", symbol: "arrow.down.to.line") { save(before.left, into: target) }
                } else {
                    line("Make a savings account on the page Accounts, and next time you can put it there.")
                }
            }
        }
        .card()
    }

    private func line(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func save(_ amount: Double, into account: Account) {
        guard !saved, let spending else { return }
        context.insert(Entry(kind: .transfer, amount: (amount * 100).rounded() / 100, date: .now, category: nil,
                             account: spending, toAccount: account, note: "Left over from \(model.period(offset: -1).title(now: model.today))"))
        try? context.save()
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { saved = true }
    }
}

/// An envelope that gets its notes again, in its turn.
private struct FillingEnvelope: View {
    let envelope: Envelope
    let delay: Double
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var level = 0.0
    @State private var flap = -1.0

    var body: some View {
        VStack(spacing: 2) {
            EnvelopeView(tint: Theme.color(envelope.category.colorIndex), level: level, flap: flap)
            Text(envelope.category.name)
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.ink)
            Text(model.money(envelope.left))
                .font(Theme.Typeface.footnote.monospacedDigit())
                .foregroundStyle(Theme.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
        .onAppear {
            let isEmpty = envelope.isEmpty
            guard !reduceMotion else {
                level = envelope.level
                flap = isEmpty ? -1 : 1
                return
            }
            guard !isEmpty else { return }
            withAnimation(Motion.flap.delay(delay)) { flap = 1 }
            withAnimation(Motion.notes.delay(delay + 0.22)) { level = envelope.level }
        }
    }
}

/// Uncovers words from left to right with a soft edge, as a pen would write them.
struct WrittenMask: View, Animatable {
    var progress: Double
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let edge = progress * 1.15
        LinearGradient(stops: [.init(color: .black, location: max(min(edge - 0.15, 1), 0)), .init(color: .clear, location: max(min(edge, 1), 0))],
                       startPoint: .leading, endPoint: .trailing)
            .overlay { if progress >= 1 { Color.black } }
    }
}
