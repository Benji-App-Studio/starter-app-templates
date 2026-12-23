import Observation
import PencilKit
import SwiftData

/// State of one drawing session: the journal being drawn in, the page on screen, the tool, colour
/// and size, and the undo state. Ink is saved a moment after each stroke and when the page changes.
@Observable
final class CanvasController {
    let journal: Journal
    private(set) var pageIndex: Int
    var tool: DrawingTool = .pen
    var color: UInt32 = PaletteConfig.defaultColor
    private(set) var sizes: [DrawingTool: ToolSize] = [:]
    private(set) var canUndo = false
    private(set) var canRedo = false
    /// Counts undo and redo steps, for the haptic.
    private(set) var historySteps = 0
    /// Where the page sits inside the canvas, for overlays that line up with it.
    var pageFrame: CGRect = .zero
    var isAdjustingPhotos = false
    var selectedPhotoID: UUID?
    /// Bumps when photos change so the underlay redraws.
    private(set) var photoVersion = 0
    /// +1 after turning forward, -1 after turning back. Drives the page-turn transition.
    private(set) var turnDirection = 1

    @ObservationIgnored weak var canvas: QuireCanvasView?
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var pendingDrawing: PKDrawing?
    @ObservationIgnored private var toolBeforeEraser: DrawingTool = .pen
    @ObservationIgnored private let context: ModelContext

    init(journal: Journal, pageIndex: Int, context: ModelContext) {
        self.journal = journal
        self.context = context
        self.pageIndex = min(max(pageIndex, 0), max(journal.pages.count - 1, 0))
    }

    var pages: [Page] { journal.sortedPages }

    var page: Page? {
        let pages = pages
        return pages.indices.contains(pageIndex) ? pages[pageIndex] : nil
    }

    var pageLabel: String { "\(pageIndex + 1) of \(max(pages.count, 1))" }
    var hasNextPage: Bool { pageIndex < pages.count - 1 }
    var hasPreviousPage: Bool { pageIndex > 0 }

    func size(for tool: DrawingTool) -> ToolSize {
        sizes[tool] ?? .medium
    }

    func setSize(_ size: ToolSize, for tool: DrawingTool) {
        sizes[tool] = size
    }

    var pkTool: PKTool {
        tool.pkTool(color: color, size: size(for: tool))
    }

    func select(_ tool: DrawingTool) {
        if tool == .eraser, self.tool != .eraser { toolBeforeEraser = self.tool }
        self.tool = tool
    }

    /// Picking a colour while erasing or cutting goes back to the last ink tool.
    func pick(_ color: UInt32) {
        self.color = color
        if !tool.usesColor { tool = toolBeforeEraser.usesColor ? toolBeforeEraser : .pen }
    }

    // MARK: Ink

    func drawingChanged(_ drawing: PKDrawing) {
        refreshUndoState()
        pendingDrawing = drawing
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            self?.flush()
        }
    }

    func refreshUndoState() {
        canUndo = canvas?.undoManager?.canUndo ?? false
        canRedo = canvas?.undoManager?.canRedo ?? false
    }

    /// Writes any unsaved ink to the page now.
    func flush() {
        saveTask?.cancel()
        guard let drawing = pendingDrawing, let page else { return }
        pendingDrawing = nil
        page.drawingData = drawing.dataRepresentation()
        JournalStore.refreshThumbnail(page)
        try? context.save()
    }

    func undo() {
        guard canvas?.undoManager?.canUndo == true else { return }
        canvas?.undoManager?.undo()
        historySteps += 1
        refreshUndoState()
    }

    func redo() {
        guard canvas?.undoManager?.canRedo == true else { return }
        canvas?.undoManager?.redo()
        historySteps += 1
        refreshUndoState()
    }

    // MARK: Pages

    func turn(by delta: Int) {
        let target = pageIndex + delta
        guard pages.indices.contains(target) else { return }
        flush()
        endPhotoAdjust()
        let direction = delta > 0 ? 1 : -1
        guard direction != turnDirection else {
            show(target)
            return
        }
        // The outgoing page keeps the transition it last rendered with, so the new direction
        // has to land one update before the page changes.
        turnDirection = direction
        Task { [weak self] in self?.show(target) }
    }

    private func show(_ index: Int) {
        guard pages.indices.contains(index) else { return }
        pageIndex = index
        canUndo = false
        canRedo = false
    }

    func addPage() {
        flush()
        JournalStore.addPage(to: journal, in: context)
        try? context.save()
        turn(by: pages.count - 1 - pageIndex)
    }

    func setTemplate(_ template: PageTemplate) {
        guard let page else { return }
        page.template = template
        JournalStore.refreshThumbnail(page)
        photoVersion += 1
    }

    // MARK: Photos

    func addPhoto(_ data: Data) {
        guard let page, let photo = JournalStore.addPhoto(data, to: page, in: context) else { return }
        try? context.save()
        photoVersion += 1
        selectedPhotoID = photo.id
        isAdjustingPhotos = true
    }

    func updatePhoto(_ id: UUID, frame: CGRect) {
        guard let photo = page?.photos.first(where: { $0.id == id }) else { return }
        photo.unitFrame = frame
        photoVersion += 1
    }

    func deletePhoto(_ id: UUID) {
        guard let page, let photo = page.photos.first(where: { $0.id == id }) else { return }
        context.delete(photo)
        selectedPhotoID = nil
        photoVersion += 1
        if page.photos.allSatisfy({ $0.id == id }) { isAdjustingPhotos = false }
    }

    func beginPhotoAdjust() {
        canvas?.fitPage(animated: true)
        selectedPhotoID = page?.sortedPhotos.last?.id
        isAdjustingPhotos = true
    }

    func endPhotoAdjust() {
        guard isAdjustingPhotos else { return }
        isAdjustingPhotos = false
        selectedPhotoID = nil
        if let page {
            JournalStore.refreshThumbnail(page)
            try? context.save()
        }
    }

    // MARK: Export

    func pageImage(paper: Bool) -> UIImage? {
        flush()
        return page.map { PageRenderer.image(for: $0, paper: paper) }
    }

    func journalPDF(paper: Bool) -> Data {
        flush()
        return PageRenderer.pdfData(for: pages, paper: paper)
    }
}
