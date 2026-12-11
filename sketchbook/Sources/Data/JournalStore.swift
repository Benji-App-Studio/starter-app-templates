import PencilKit
import SwiftData
import UIKit

/// Every change to journals and pages goes through here so ordering and thumbnails stay right.
enum JournalStore {
    static func all(_ context: ModelContext) -> [Journal] {
        let descriptor = FetchDescriptor<Journal>(sortBy: [SortDescriptor(\.sortIndex), SortDescriptor(\.createdAt)])
        return (try? context.fetch(descriptor)) ?? []
    }

    /// Journals that count toward the free limit.
    static func userJournalCount(_ context: ModelContext) -> Int {
        all(context).filter { $0.kind == .user }.count
    }

    /// A new journal goes to the front of the shelf with one blank page.
    @discardableResult
    static func makeJournal(
        title: String,
        coverID: String,
        band: UInt32,
        template: PageTemplate,
        kind: JournalKind = .user,
        workbookID: String? = nil,
        firstPage: Bool = true,
        in context: ModelContext
    ) -> Journal {
        let front = (all(context).map(\.sortIndex).min() ?? 1) - 1
        let journal = Journal(title: title, coverID: coverID, bandHex: band, template: template, kind: kind, sortIndex: front, workbookID: workbookID)
        context.insert(journal)
        if firstPage { addPage(to: journal, in: context) }
        return journal
    }

    @discardableResult
    static func addPage(to journal: Journal, prompt: String? = nil, tutorialStepID: String? = nil, drawing: PKDrawing = PKDrawing(), in context: ModelContext) -> Page {
        let page = Page(index: (journal.pages.map(\.index).max() ?? -1) + 1, template: journal.template, prompt: prompt, tutorialStepID: tutorialStepID, drawing: drawing)
        context.insert(page)
        page.journal = journal
        page.thumbnail = PageRenderer.thumbnailData(for: page)
        journal.updatedAt = .now
        return page
    }

    @discardableResult
    static func duplicate(_ page: Page, in context: ModelContext) -> Page? {
        guard let journal = page.journal else { return nil }
        for other in journal.pages where other.index > page.index { other.index += 1 }
        let copy = Page(index: page.index + 1, template: page.template, prompt: page.prompt, drawing: page.drawing)
        context.insert(copy)
        copy.journal = journal
        for photo in page.photos {
            let photoCopy = PagePhoto(imageData: photo.imageData, frame: photo.unitFrame)
            context.insert(photoCopy)
            photoCopy.page = copy
        }
        copy.thumbnail = page.thumbnail
        journal.updatedAt = .now
        return copy
    }

    /// Moves a page to the end of another journal.
    static func move(_ page: Page, to journal: Journal) {
        guard let source = page.journal, source.id != journal.id else { return }
        let oldIndex = page.index
        page.index = (journal.pages.map(\.index).max() ?? -1) + 1
        page.journal = journal
        for other in source.pages where other.index > oldIndex { other.index -= 1 }
        source.updatedAt = .now
        journal.updatedAt = .now
    }

    static func delete(_ page: Page, in context: ModelContext) {
        guard let journal = page.journal else {
            context.delete(page)
            return
        }
        let oldIndex = page.index
        context.delete(page)
        for other in journal.pages where other.id != page.id && other.index > oldIndex { other.index -= 1 }
        journal.updatedAt = .now
    }

    static func delete(_ journal: Journal, in context: ModelContext) {
        context.delete(journal)
    }

    static func refreshThumbnail(_ page: Page) {
        page.thumbnail = PageRenderer.thumbnailData(for: page)
        page.updatedAt = .now
        page.journal?.updatedAt = .now
    }

    /// Adds a photo centred on the page at 60% width, keeping its shape.
    @discardableResult
    static func addPhoto(_ data: Data, to page: Page, in context: ModelContext) -> PagePhoto? {
        guard let image = UIImage(data: data) else { return nil }
        let stored = downscaled(image).jpegData(compressionQuality: 0.85) ?? data
        let aspect = image.size.height / max(image.size.width, 1)
        let width = 0.6
        let height = min(0.8, width * aspect * PageGeometry.size.width / PageGeometry.size.height)
        let fittedWidth = height / (aspect * PageGeometry.size.width / PageGeometry.size.height)
        let frame = CGRect(x: (1 - fittedWidth) / 2, y: (1 - height) / 2, width: fittedWidth, height: height)
        let photo = PagePhoto(imageData: stored, frame: frame)
        context.insert(photo)
        photo.page = page
        refreshThumbnail(page)
        return photo
    }

    /// A journal can only stay private while a code exists to open it.
    static func releasePrivateJournalsWithoutCode(in context: ModelContext) {
        guard !PasscodeStore.isSet else { return }
        let locked = all(context).filter(\.isPrivate)
        guard !locked.isEmpty else { return }
        for journal in locked { journal.isPrivate = false }
        try? context.save()
    }

    /// The how-to journal, made once. Comes back after "Delete my data".
    static func ensureTutorial(in context: ModelContext) {
        guard !all(context).contains(where: { $0.kind == .tutorial }) else { return }
        let journal = Journal(title: TutorialConfig.journalTitle, coverID: TutorialConfig.coverID, bandHex: TutorialConfig.band, template: .plain, kind: .tutorial, sortIndex: 1000)
        context.insert(journal)
        for step in TutorialConfig.steps {
            addPage(to: journal, tutorialStepID: step.id, drawing: step.drawing(), in: context)
        }
    }

    static func makeWorkbookJournal(_ workbook: Workbook, in context: ModelContext) -> Journal {
        let journal = makeJournal(title: workbook.title, coverID: workbook.coverID, band: workbook.band, template: .plain, kind: .workbook, workbookID: workbook.id, firstPage: false, in: context)
        for exercise in workbook.exercises {
            addPage(to: journal, prompt: exercise, in: context)
        }
        return journal
    }

    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: PagePhoto.self)
        try? context.delete(model: Page.self)
        try? context.delete(model: Journal.self)
        try? context.save()
    }

    private static func downscaled(_ image: UIImage) -> UIImage {
        let longest: CGFloat = 1600
        let side = max(image.size.width, image.size.height)
        guard side > longest else { return image }
        let scale = longest / side
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
