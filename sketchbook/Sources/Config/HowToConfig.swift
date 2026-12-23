import Foundation

/// The How to Use reference. Tools come from `DrawingTool`; basics are written here.
enum HowToConfig {
    static let basics: [HowToTopic] = [
        HowToTopic(id: "journals", symbol: "books.vertical", title: "Journals", body: "Swipe the shelf on Home to find a journal, tap it to open its pages. Plus makes a new one; the dots let you change its cover, band and ruling."),
        HowToTopic(id: "pages", symbol: "doc.on.doc", title: "Pages", body: "Tap a page to draw on it. Long-press a page to duplicate it, move it to another journal, change its ruling or delete it."),
        HowToTopic(id: "turning", symbol: "hand.draw", title: "Turning pages", body: "While drawing, swipe in from the left or right edge of the page. Swiping past the last page adds a new one. The page number at the top also turns pages."),
        HowToTopic(id: "zoom", symbol: "plus.magnifyingglass", title: "Zoom", body: "Pinch to zoom in close for detail and back out to see the whole page. Fit page in the page menu snaps it back."),
        HowToTopic(id: "undo", symbol: "arrow.uturn.backward", title: "Undo and redo", body: "The curved arrows at the top step back and forward through every stroke on the page. A quick two-finger tap on the page undoes too."),
        HowToTopic(id: "colours", symbol: "paintpalette", title: "Colours", body: "Tap a swatch to pick it. Swipe the swatches for more palettes. Double-tap a swatch to mix a new shade, and plus to start a palette of your own."),
        HowToTopic(id: "photos", symbol: "photo.on.rectangle", title: "Photos", body: "Add photo in the page menu places a picture under your ink. Drag it, pinch to size it, then tap Done and draw on top."),
        HowToTopic(id: "share", symbol: "square.and.arrow.up", title: "Sharing", body: "Share a page as an image or a whole journal as a PDF, or save a page to Photos. Nothing leaves your phone until you share it."),
        HowToTopic(id: "sizes", symbol: "circle.circle", title: "Tool sizes", body: "Tap the tool you are holding again to switch between small, medium and large. Each tool remembers its own size."),
    ]

    static var tools: [HowToTopic] {
        DrawingTool.allCases.map { tool in
            HowToTopic(id: tool.rawValue, symbol: "", title: tool.title, body: tool.blurb + (FreeTier.tools.contains(tool) ? "" : " Part of Pro."))
        }
    }
}
