import Foundation
import SwiftData

/// Fills My Work for demos and screenshots: five pieces colored by the engine itself, one custom
/// palette, a few favorites and recent colors. Used by the debug row in Settings.
enum SampleData {
    private struct Piece {
        let pageID: String
        let paletteID: String
        /// How much of the page gets colored, 0 to 1.
        let coverage: Double
        let finished: Bool
        let daysAgo: Int
    }

    private static let pieces = [
        Piece(pageID: "mandalas-1", paletteID: "afterglow", coverage: 1, finished: true, daysAgo: 6),
        Piece(pageID: "flowers-1", paletteID: "sorbet", coverage: 1, finished: true, daysAgo: 4),
        Piece(pageID: "easy-1", paletteID: "prism", coverage: 1, finished: true, daysAgo: 3),
        Piece(pageID: "animals-1", paletteID: "meadow", coverage: 0.6, finished: false, daysAgo: 1),
        Piece(pageID: "ocean-1", paletteID: "tidepool", coverage: 0.35, finished: false, daysAgo: 0),
    ]

    static let favorites: Set<String> = ["mandalas-2", "animals-2", "flowers-3", "patterns-1"]
    static let recentColors = [0xE4572E, 0x3D6FD6, 0xF2B632, 0x5FA85A, 0xC7408F].map { Paint(hex: UInt32($0)) }
    static let profileName = "Sam"

    /// Colors and saves the sample pieces one at a time, yielding between them so the screen stays live.
    static func load(into context: ModelContext) async throws -> Int {
        var made = 0
        for piece in pieces {
            guard let page = Library.page(piece.pageID),
                  let palette = PaletteConfig.palette(id: piece.paletteID),
                  let image = PageArt.image(for: page.id),
                  let ink = InkLayer(image: image, side: CanvasEngine.side),
                  let engine = CanvasEngine(ink: ink, color: palette.paints[0]) else { continue }
            AutoColorist.color(engine, with: palette, coverage: piece.coverage, seed: UInt64(made + 3))
            guard let paint = engine.paintSnapshot(), let thumbnail = engine.composite(side: WorkStore.thumbnailPixels) else { continue }
            let date = Calendar.current.date(byAdding: .day, value: -piece.daysAgo, to: .now) ?? .now
            let work = Artwork(pageID: page.id, title: page.title, createdAt: date)
            work.isFinished = piece.finished
            work.revision = 1
            try WorkStore.save(id: work.id, paint: paint, ink: nil, thumbnail: thumbnail)
            context.insert(work)
            made += 1
            await Task.yield()
        }
        context.insert(CustomPalette(name: "Garden party", paints: [0x2F5D3A, 0x8BC34A, 0xFFD54F, 0xFF8A65, 0xE91E63, 0x7E57C2].map { Paint(hex: UInt32($0)) }))
        try context.save()
        return made
    }
}
