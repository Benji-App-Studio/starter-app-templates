/// The three panes on the Ranks tab.
enum RankSection: String, CaseIterable, Hashable {
    case yourRank, bodygraph, calculator

    var title: String {
        switch self {
        case .yourRank: "Your rank"
        case .bodygraph: "Bodygraph"
        case .calculator: "Calculator"
        }
    }
}
