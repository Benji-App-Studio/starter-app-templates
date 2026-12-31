import Foundation

/// Two-column card files: front, back. Reads commas, semicolons or tabs, and quoted fields that hold
/// separators, quotes and line breaks. Kept free of SwiftUI so `scripts/test-scheduler.sh` can check it.
nonisolated enum CSV {
    static func parse(_ text: String) -> [CSVRow] {
        // A file says nowhere which separator it uses: the right one gives the most two-column rows.
        let readings = ["\t", ";", ","].map { records(text, separator: $0) }
        let best = readings.enumerated().max { first, second in
            let (a, b) = (score(first.element), score(second.element))
            return a == b ? first.offset > second.offset : a < b
        }
        let rows: [CSVRow] = (best?.element ?? []).compactMap { fields in
            guard fields.count >= 2 else { return nil }
            let front = fields[0].trimmingCharacters(in: .whitespacesAndNewlines)
            let back = fields[1].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !front.isEmpty, !back.isEmpty else { return nil }
            return CSVRow(front: front, back: back)
        }
        return rows.first.map(isTitle) == true ? Array(rows.dropFirst()) : rows
    }

    /// The names of the columns, which many programs write in the first row.
    private static func isTitle(_ row: CSVRow) -> Bool {
        ["front", "question", "term", "word"].contains(row.front.lowercased())
            && ["back", "answer", "definition", "translation", "meaning"].contains(row.back.lowercased())
    }

    static func make(_ rows: [CSVRow]) -> String {
        rows.map { "\(quote($0.front)),\(quote($0.back))" }.joined(separator: "\n") + "\n"
    }

    /// The text of a file saved by a spreadsheet: UTF-8 or UTF-16 with or without a byte order mark,
    /// else the old Windows encoding, which reads any bytes.
    static func decode(_ data: Data) -> String? {
        if data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF]) {
            return String(data: data, encoding: .utf16)
        }
        let body = data.starts(with: [0xEF, 0xBB, 0xBF]) ? data.dropFirst(3) : data
        return String(data: body, encoding: .utf8) ?? String(data: body, encoding: .windowsCP1252)
    }

    private static func quote(_ value: String) -> String {
        guard value.contains(where: { ",;\t\"\n\r".contains($0) }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func score(_ records: [[String]]) -> Int {
        records.reduce(0) { $0 + ($1.count == 2 ? 2 : ($1.count > 2 ? 1 : 0)) }
    }

    /// Walks the file one character at a time. Only a quote at the start of a field opens a quoted
    /// field, so an inch mark inside a word stays a plain character.
    private static func records(_ text: String, separator: Character) -> [[String]] {
        let characters = Array(text)
        var records: [[String]] = []
        var fields: [String] = []
        var field = ""
        var isQuoted = false
        var index = 0
        while index < characters.count {
            let character = characters[index]
            let next = index + 1 < characters.count ? characters[index + 1] : nil
            if isQuoted {
                if character != "\"" {
                    field.append(character)
                } else if next == "\"" {
                    field.append("\"")
                    index += 1
                } else {
                    isQuoted = false
                }
            } else if character == "\"" && field.allSatisfy(\.isWhitespace) {
                field = ""
                isQuoted = true
            } else if character == separator {
                fields.append(field)
                field = ""
            } else if character.isNewline {
                records.append(fields + [field])
                fields = []
                field = ""
            } else {
                field.append(character)
            }
            index += 1
        }
        records.append(fields + [field])
        return records
    }
}
