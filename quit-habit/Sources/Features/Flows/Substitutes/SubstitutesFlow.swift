import SwiftData
import SwiftUI

/// "I configure my substitutes": gum, lozenges, patches or an e-cigarette, its strength, pack and
/// price, so what you spend on it comes off your money saved.
struct SubstitutesFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Substitute.createdAt) private var substitutes: [Substitute]
    @State private var path: [SubstituteStep] = [.pick]
    @State private var kind: SubstituteKind = .gum
    @State private var strength = ""
    @State private var perPack: Int?
    @State private var packCost: Double?
    @State private var perDay = 4
    @State private var saved = 0
    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        page
            .id(step)
            .transition(Motion.transition(reduceMotion: reduceMotion))
            .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: path)
            .sensoryFeedback(.success, trigger: saved)
    }

    private var step: SubstituteStep { path.last ?? .pick }

    @ViewBuilder private var page: some View {
        switch step {
        case .pick:
            FlowPage(title: "My substitutes", accent: Theme.accentInk, leading: .close, onLeading: router.close, buttonTitle: nil) {
                Text("Using something to help? Add it and \(AppConfig.name) keeps your savings honest.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(SubstituteKind.allCases) { item in
                        SubstituteTile(kind: item, isConfigured: substitutes.contains { $0.kindValue == item }) {
                            kind = item
                            strength = ""
                            perPack = nil
                            go(.why)
                        }
                    }
                }
                if !substitutes.isEmpty {
                    VStack(spacing: Theme.Spacing.sm) {
                        SectionTitle(title: "Configured")
                        ForEach(substitutes) { item in
                            SubstituteRow(substitute: item, currencyCode: model.profile.currencyCode) { remove(item) }
                        }
                    }
                }
            }
        case .why:
            FlowPage(title: "Why use \(kind.singular == "refill" ? "an e-cigarette" : "a \(kind.singular)")?", onLeading: back, buttonTitle: "Configure", onContinue: { go(.strength) }) {
                kind.art.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
                Text(kind.why).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            }
        case .strength:
            FlowPage(title: "Which strength?", onLeading: back, canContinue: !strength.isEmpty, onContinue: { go(.pack) }) {
                SuggestionChips(options: kind.strengths, text: $strength)
            }
        case .pack:
            FlowPage(title: "How many per pack?", onLeading: back, canContinue: (perPack ?? 0) > 0, onContinue: { go(.cost) }) {
                ForEach(kind.packSizes, id: \.self) { size in
                    AnswerRow(title: "\(size)", isSelected: perPack == size) { perPack = size }
                }
                .sensoryFeedback(.selection, trigger: perPack)
            }
        case .cost:
            FlowPage(title: "How much does a pack cost?", onLeading: back, canContinue: (packCost ?? 0) > 0, onContinue: { go(.perDay) }) {
                TextField("Price", value: $packCost, format: .currency(code: model.profile.currencyCode))
                    .keyboardType(.decimalPad)
                    .font(Theme.Typeface.figure)
                    .card(padding: Theme.Spacing.sm)
            }
        case .perDay:
            FlowPage(title: "How many a day?", onLeading: back, buttonTitle: "Save", onContinue: save) {
                Stepper(value: $perDay, in: 1...60) {
                    Text("\(perDay) a day").font(Theme.Typeface.figure).foregroundStyle(Theme.ink).monospacedDigit()
                }
                .card(padding: Theme.Spacing.sm)
            }
        case .done:
            FlowPage(title: "All set", leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.close) {
                Text("What you spend on \(kind.title.lowercased().replacingOccurrences(of: "my ", with: "")) now comes off your money saved. Change it any time here.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
            }
        }
    }

    private func go(_ next: SubstituteStep) {
        path.append(next)
    }

    private func back() {
        path.removeLast()
    }

    private func save() {
        context.insert(Substitute(kind: kind, strength: strength, perPack: perPack ?? 1, packCost: packCost ?? 0,
                                  perDay: perDay, name: kind.title))
        try? context.save()
        saved += 1
        path.append(.done)
    }

    private func remove(_ substitute: Substitute) {
        context.delete(substitute)
        try? context.save()
    }
}
