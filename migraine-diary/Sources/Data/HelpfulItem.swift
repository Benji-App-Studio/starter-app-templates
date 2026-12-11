import Foundation

/// Something tried and how the person rated it across their records.
struct HelpfulItem: Identifiable, Hashable {
    let name: String
    let symbol: String
    let helped: Int
    let somewhat: Int
    let didntHelp: Int

    var id: String { name }
    var rated: Int { helped + somewhat + didntHelp }
}
