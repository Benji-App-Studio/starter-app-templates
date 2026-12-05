import Foundation

/// Lookups over the bundled collections and pages.
enum Library {
    static let categories = LibraryConfig.collections
    static let pages = categories.flatMap(\.pages)

    static func category(_ id: String) -> PageCategory? {
        categories.first { $0.id == id }
    }

    static func page(_ id: String) -> ColoringPage? {
        pages.first { $0.id == id }
    }

    static func category(of page: ColoringPage) -> PageCategory? {
        category(page.categoryID)
    }

    /// The page of the day: the same for everyone on a given date, free to color, and it walks
    /// through the whole library before repeating.
    static func daily(on date: Date = .now, calendar: Calendar = .current) -> ColoringPage {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        // Step by a number that shares no factor with the page count, so collections alternate.
        return pages[(day * 7) % pages.count]
    }

    /// Pages from the collections picked in onboarding, then the rest, skipping today's page.
    static func suggested(for categoryIDs: [String], limit: Int = 8) -> [ColoringPage] {
        let picked = categories.filter { categoryIDs.contains($0.id) }
        let source = picked.isEmpty ? categories : picked
        // One page from each picked collection in turn, so the row is varied.
        var result: [ColoringPage] = []
        let longest = source.map(\.pages.count).max() ?? 0
        for index in 0..<longest {
            for category in source where index < category.pages.count {
                result.append(category.pages[index])
            }
        }
        return Array(result.prefix(limit))
    }

    static func search(_ text: String) -> [ColoringPage] {
        let query = text.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        return pages.filter { page in
            page.title.localizedStandardContains(query)
                || (category(of: page)?.title.localizedStandardContains(query) ?? false)
        }
    }
}
