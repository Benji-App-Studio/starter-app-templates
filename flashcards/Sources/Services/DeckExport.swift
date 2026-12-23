import CoreTransferable
import UniformTypeIdentifiers

/// A deck as a CSV file for the share sheet. The file is written only when it is shared.
nonisolated struct DeckExport: Transferable {
    let name: String
    let rows: [CSVRow]

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { export in
            let safe = export.name.components(separatedBy: CharacterSet(charactersIn: "/\\:")).joined(separator: "-")
            let url = FileManager.default.temporaryDirectory.appending(path: "\(safe).csv")
            try CSV.make(export.rows).write(to: url, atomically: true, encoding: .utf8)
            return SentTransferredFile(url)
        }
    }
}

extension Deck {
    var export: DeckExport {
        DeckExport(name: name, rows: cards.sorted { $0.createdAt < $1.createdAt }.map { CSVRow(front: $0.front, back: $0.back) })
    }
}
