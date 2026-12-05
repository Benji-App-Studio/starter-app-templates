import Foundation

/// Two-column card files: front, back. Reads commas, semicolons or tabs and quoted fields.
nonisolated enum CSV {
    static func parse(_ text: String) -> [CSVRow] {
        let lines = text.replacingOccurrences(of: "\r\n", with: "\n").split(separator: "\n", omittingEmptySubsequences: true)
        guard let first = lines.first else { return [] }
        let separator: Character = first.contains("\t") ? "\t" : (first.contains(";") && !first.contains(",") ? ";" : ",")
        return lines.compactMap { line in
            let fields = split(String(line), by: separator)
            guard fields.count >= 2 else { return nil }
            let front = fields[0].trimmingCharacters(in: .whitespaces)
            let back = fields[1].trimmingCharacters(in: .whitespaces)
            guard !front.isEmpty, !back.isEmpty else { return nil }
            return CSVRow(front: front, back: back)
        }
    }

    static func make(_ rows: [CSVRow]) -> String {
        rows.map { "\(quote($0.front)),\(quote($0.back))" }.joined(separator: "\n") + "\n"
    }

    private static func quote(_ value: String) -> String {
        guard value.contains(",") || value.contains("\"") || value.contains("\n") else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func split(_ line: String, by separator: Character) -> [String] {
        var fields: [String] = []
        var current = ""
        var quoted = false
        var iterator = line.makeIterator()
        while let char = iterator.next() {
            if char == "\"" {
                if quoted, let next = iterator.next() {
                    if next == "\"" { current.append("\"") } else {
                        quoted = false
                        if next == separator { fields.append(current); current = "" } else { current.append(next) }
                    }
                } else {
                    quoted.toggle()
                }
            } else if char == separator && !quoted {
                fields.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        fields.append(current)
        return fields
    }
}
