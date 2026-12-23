import CoreGraphics
import Foundation

/// What the canvas should open. `MainView` shows the canvas for as long as one of these is set.
struct CanvasRequest: Identifiable {
    enum Source {
        /// A fresh copy of a library page.
        case page(ColoringPage)
        /// A saved piece from My Work.
        case work(UUID)
        /// A picture brought in from Photos or Files, already turned into line work.
        case imported(CGImage)
        /// An empty sheet.
        case blank
    }

    let id = UUID()
    let source: Source
}
