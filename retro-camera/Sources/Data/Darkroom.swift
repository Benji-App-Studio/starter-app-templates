import Foundation
import SwiftData

/// Develops a photo with a recipe and files it in the roll: the full print, a thumbnail and the
/// original (so the photo can be edited again later).
enum Darkroom {
    static let printPixels: CGFloat = 3000
    /// The same as the print, so a photo edited again later is as sharp as the first time.
    static let originalPixels = printPixels
    static let thumbnailPixels: CGFloat = 600

    enum Failure: Error {
        case render
    }

    /// Adds a new photo to the roll. Returns the inserted item.
    @discardableResult
    static func develop(_ source: SourceImage, recipe: EditRecipe, in context: ModelContext) async throws -> RollItem {
        let item = RollItem(kind: .photo, recipe: recipe)
        try await file(item, in: context) {
            try await writeFiles(for: item.id, source: source, recipe: recipe, keepOriginal: true)
        }
        return item
    }

    /// Re-develops an existing photo from its stored original with a new recipe.
    static func redevelop(_ item: RollItem, source: SourceImage, recipe: EditRecipe, in context: ModelContext) async throws {
        try await writeFiles(for: item.id, source: source, recipe: recipe, keepOriginal: false)
        item.recipeData = recipe.encoded()
        try context.save()
    }

    /// Files a finished collage (already rendered) in the roll.
    @discardableResult
    static func fileCollage(_ jpeg: Data, in context: ModelContext) async throws -> RollItem {
        let item = RollItem(kind: .collage, recipe: nil)
        guard let source = SourceImage(data: jpeg),
              let thumb = await FilmEngine.shared.encodeJPEG(source, maxPixel: thumbnailPixels) else {
            throw Failure.render
        }
        try await file(item, in: context) {
            try await RollFiles.write(jpeg, to: RollFiles.full(item.id))
            try await RollFiles.write(thumb, to: RollFiles.thumbnail(item.id))
        }
        return item
    }

    /// Writes the files, then adds the row. When either fails, nothing of the print is left behind.
    private static func file(_ item: RollItem, in context: ModelContext, writing: () async throws -> Void) async throws {
        do {
            try await writing()
            context.insert(item)
            try context.save()
        } catch {
            context.delete(item)
            await RollFiles.delete(item.id)
            throw error
        }
    }

    static func delete(_ items: [RollItem], in context: ModelContext) {
        let ids = items.map(\.id)
        items.forEach(context.delete)
        try? context.save()
        // The files go afterwards, off the main thread, so they do not hold up the motion.
        Task {
            for id in ids { await RollFiles.delete(id) }
        }
    }

    /// The stored original of a photo, for re-editing.
    static func original(of item: RollItem) async -> SourceImage? {
        let url = item.kind == .photo ? RollFiles.original(item.id) : RollFiles.full(item.id)
        return await ImageFiles.data(url).flatMap(SourceImage.init(data:))
    }

    private static func writeFiles(for id: UUID, source: SourceImage, recipe: EditRecipe, keepOriginal: Bool) async throws {
        let engine = FilmEngine.shared
        guard let developed = await engine.renderJPEG(source, recipe: recipe, maxPixel: printPixels),
              let printSource = SourceImage(data: developed),
              let thumb = await engine.encodeJPEG(printSource, maxPixel: thumbnailPixels) else {
            throw Failure.render
        }
        if keepOriginal {
            guard let original = await engine.encodeJPEG(source, maxPixel: originalPixels) else { throw Failure.render }
            try await RollFiles.write(original, to: RollFiles.original(id))
        }
        try await RollFiles.write(developed, to: RollFiles.full(id))
        try await RollFiles.write(thumb, to: RollFiles.thumbnail(id))
    }
}
