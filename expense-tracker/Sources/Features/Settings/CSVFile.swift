import CoreTransferable
import Foundation
import UniformTypeIdentifiers

/// Every entry as a CSV file for the share sheet.
nonisolated struct CSVFile: Transferable {
    let text: String
    let fileName: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { file in
            Data(file.text.utf8)
        }
        .suggestedFileName { $0.fileName }
    }

    @MainActor static func make(entries: [Entry], currency: String) -> CSVFile {
        var lines = ["Date,Type,Amount,Currency,Category,Account,To account,Paid,Repeats,Note"]
        let dateStyle = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
        for entry in entries.sorted(by: { $0.date < $1.date }) {
            let fields = [
                entry.date.formatted(dateStyle),
                entry.kind.title,
                entry.amount.formatted(.number.grouping(.never).precision(.fractionLength(2)).locale(Locale(identifier: "en_US_POSIX"))),
                currency,
                entry.category?.name ?? "",
                entry.account?.name ?? "",
                entry.toAccount?.name ?? "",
                entry.paid ? "Yes" : "No",
                entry.repeatRule.title,
                entry.note,
            ]
            lines.append(fields.map(escape).joined(separator: ","))
        }
        return CSVFile(text: lines.joined(separator: "\n"), fileName: "\(AppConfig.name) entries.csv")
    }

    private static func escape(_ field: String) -> String {
        guard field.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" }) else { return field }
        return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}
