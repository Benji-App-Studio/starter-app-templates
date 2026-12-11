import Foundation
import PencilKit
import SwiftData

/// One page of a journal: PencilKit ink over a ruling and any imported photos.
@Model
final class Page {
    var id: UUID
    /// Position in the journal, from 0.
    var index: Int
    @Attribute(.externalStorage) var drawingData: Data
    var templateRaw: String
    /// A daily prompt or workbook exercise shown on the page.
    var prompt: String?
    /// The how-to card this page belongs to, in the tutorial journal.
    var tutorialStepID: String?
    @Attribute(.externalStorage) var thumbnail: Data?
    var createdAt: Date
    var updatedAt: Date
    var journal: Journal?
    @Relationship(deleteRule: .cascade, inverse: \PagePhoto.page)
    var photos: [PagePhoto] = []

    init(index: Int, template: PageTemplate, prompt: String? = nil, tutorialStepID: String? = nil, drawing: PKDrawing = PKDrawing()) {
        id = UUID()
        self.index = index
        drawingData = drawing.dataRepresentation()
        templateRaw = template.rawValue
        self.prompt = prompt
        self.tutorialStepID = tutorialStepID
        createdAt = .now
        updatedAt = .now
    }

    var template: PageTemplate {
        get { PageTemplate(rawValue: templateRaw) ?? .plain }
        set { templateRaw = newValue.rawValue }
    }

    var drawing: PKDrawing {
        (try? PKDrawing(data: drawingData)) ?? PKDrawing()
    }

    var sortedPhotos: [PagePhoto] { photos.sorted { $0.createdAt < $1.createdAt } }

    var isBlank: Bool { drawing.strokes.isEmpty && photos.isEmpty }
}
