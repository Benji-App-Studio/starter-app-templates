import CoreGraphics
import Foundation

/// Rebuilds a saved work's line layer and full-size picture without opening the canvas.
enum WorkRenderer {
    static func ink(for work: Artwork) -> InkLayer? {
        switch work.pageID {
        case ColoringPage.importedID:
            WorkStore.ink(for: work.id).flatMap { InkLayer(image: $0, side: CanvasEngine.side) }
        case ColoringPage.blankID:
            InkLayer(blankSide: CanvasEngine.side)
        default:
            PageArt.image(for: work.pageID).flatMap { InkLayer(image: $0, side: CanvasEngine.side) }
        }
    }

    /// The finished picture at full size, written to a temporary PNG for sharing.
    static func exportFile(for work: Artwork) -> URL? {
        guard let ink = ink(for: work),
              let image = PageCompositor.image(paint: WorkStore.paint(for: work.id), inkMask: ink.maskImage, outline: work.outline, side: CanvasEngine.side)
        else { return nil }
        return WorkStore.exportFile(image, named: work.title)
    }

    /// Copies a work's files and row. Returns the copy.
    static func duplicate(_ work: Artwork) -> Artwork? {
        let copy = Artwork(pageID: work.pageID, title: "\(work.title) copy")
        copy.outlineHex = work.outlineHex
        do {
            try FileManager.default.createDirectory(at: WorkStore.root, withIntermediateDirectories: true)
            try FileManager.default.copyItem(at: WorkStore.folder(for: work.id), to: WorkStore.folder(for: copy.id))
            return copy
        } catch {
            return nil
        }
    }
}
