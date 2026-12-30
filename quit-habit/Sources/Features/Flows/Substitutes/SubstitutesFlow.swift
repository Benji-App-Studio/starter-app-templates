import SwiftData
import SwiftUI

/// "I configure my substitutes": gum, lozenges, patches or an e-cigarette, its strength, pack and
/// price, so what you spend on it comes off your money saved.
struct SubstitutesFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @Query(sort: \Substitute.createdAt) private var substitutes: [Substitute]
    @State private var path = StepPath(SubstituteStep.pick)
    @State private var kind: SubstituteKind = .gum
    @State private var strength = ""
    @State private var perPack: Int?
    @State private var packCost: Double?
    @State private var perDay = 4
    @State private var saved = 0

    var body: some View {
        page
            .stepPages(path)
            .sensoryFeedback(.success, trigger: saved)
    }


    @ViewBuilder private var page: some View {
        switch path.current {
        case .pick:
            FlowPage(title: "My substitutes", accent: Theme.accentInk, leading: .close, onLeading: router.close, buttonTitle: nil) {
                Text("Using something to help? Add it and \(AppConfig.name) keeps your savings honest.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                EvenGrid {
                    ForEach(SubstituteKind.allCases) { item in
                        SubstituteTile(kind: item, isConfigured: substitutes.contains { $0.kindValue == item }) {
                            choose(item)
                        }
                    }
                }
                if !substitutes.isEmpty {
                    VStack(spacing: Theme.Spacing.sm) {
                        SectionTitle(title: "Configured")
                        ForEach(substitutes) { item in
                            SubstituteRow(substitute: item, currencyCode: model.profile.currencyCode) { remove(item) }
                                .blownRow()
                        }
                    }
                }
            }
        case .why:
            FlowPage(title: "Why use \(kind.withArticle)?", onLeading: path.back, buttonTitle: "Configure", onContinue: { path.go(.strength) }) {
                kind.art.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
                Text(kind.why).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
            }
        case .strength:
            FlowPage(title: "Which strength?", onLeading: path.back, canContinue: !strength.isEmpty, onContinue: { path.go(.pack) }) {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(kind.strengths, id: \.self) { option in
                        AnswerRow(title: option, isSelected: strength == option) { strength = option }
                    }
                }
                .sensoryFeedback(.selection, trigger: strength)
            }
        case .pack:
            FlowPage(title: "How many per pack?", onLeading: path.back, canContinue: (perPack ?? 0) > 0, onContinue: { path.go(.cost) }) {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(kind.packSizes, id: \.self) { size in
                        AnswerRow(title: "\(size)", isSelected: perPack == size) { perPack = size }
                    }
                }
                .sensoryFeedback(.selection, trigger: perPack)
            }
        case .cost:
            FlowPage(title: "How much does a pack cost?", onLeading: path.back, canContinue: (packCost ?? 0) > 0, onContinue: { path.go(.perDay) }) {
                FlowAmountField(title: "Price", amount: $packCost, currencyCode: model.profile.currencyCode)
            }
        case .perDay:
            FlowPage(title: "How many a day?", onLeading: path.back, buttonTitle: "Save", onContinue: save) {
                Stepper(value: $perDay, in: 1...60) {
                    Text("\(perDay) a day").font(Theme.Typeface.figure).foregroundStyle(Theme.ink).monospacedDigit()
                }
                .card(padding: Theme.Spacing.sm)
            }
        case .done:
            FlowPage(title: "All set", leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.finish) {
                Text("What you spend on \(kind.title.lowercased().replacingOccurrences(of: "my ", with: "")) now comes off your money saved. Change it any time here.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Art.nimbusThumbs.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
            }
        }
    }

    /// Opens a kind with what is already saved for it, or empty.
    private func choose(_ item: SubstituteKind) {
        let known = substitutes.first { $0.kindValue == item }
        kind = item
        strength = known?.strength ?? ""
        perPack = known?.perPack
        packCost = known?.packCost
        perDay = known?.perDay ?? 4
        path.go(.why)
    }

    /// One row for each kind: configuring it again changes that row.
    private func save() {
        if let known = substitutes.first(where: { $0.kindValue == kind }) {
            known.strength = strength
            known.perPack = perPack ?? 1
            known.packCost = packCost ?? 0
            known.perDay = perDay
        } else {
            context.insert(Substitute(kind: kind, strength: strength, perPack: perPack ?? 1, packCost: packCost ?? 0,
                                      perDay: perDay, name: kind.title))
        }
        try? context.save()
        saved += 1
        path.end(on: .done)
    }

    private func remove(_ substitute: Substitute) {
        withAnimation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion)) {
            context.delete(substitute)
            try? context.save()
        }
    }
}
