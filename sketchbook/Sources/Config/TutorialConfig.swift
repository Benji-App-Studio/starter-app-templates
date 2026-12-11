import PencilKit

/// The bundled "Start Here" journal. Each step becomes a page with a card and demo ink drawn in code.
enum TutorialConfig {
    static let journalTitle = "Start Here"
    static let coverID = "cover-hills"
    static let band: UInt32 = 0xE8A030

    static let steps: [TutorialStep] = [
        TutorialStep(
            id: "welcome",
            title: "Welcome to your first journal",
            body: "Every page is yours to fill. Pinch to zoom in close. Swipe in from the left or right edge to turn the page.",
            symbol: "book.pages"
        ) {
            PKDrawing(strokes: [
                StrokeFactory.stroke(StrokeFactory.wave(from: CGPoint(x: 120, y: 620), length: 528, amplitude: 36), ink: .fountainPen, color: 0x23395B, width: 5),
                StrokeFactory.stroke(StrokeFactory.spiral(center: CGPoint(x: 384, y: 820), turns: 3.5, spacing: 22), ink: .pencil, color: 0x5E5A52, width: 4),
            ])
        },
        TutorialStep(
            id: "tools",
            title: "Pick up a tool",
            body: "Tap a tool in the tray to use it. Tap it again to switch between small, medium and large.",
            symbol: "pencil.and.scribble"
        ) {
            let inks: [(PKInkingTool.InkType, UInt32, CGFloat)] = [
                (.pencil, 0x5E5A52, 6), (.fountainPen, 0x1C1A17, 5), (.marker, 0xF2D35B, 24), (.monoline, 0x2F6FA8, 5),
            ]
            return PKDrawing(strokes: inks.enumerated().map { offset, item in
                StrokeFactory.stroke(
                    StrokeFactory.wave(from: CGPoint(x: 140, y: 560 + CGFloat(offset) * 90), length: 480, amplitude: 14, waves: 2),
                    ink: item.0, color: item.1, width: item.2
                )
            })
        },
        TutorialStep(
            id: "color",
            title: "Choose a colour",
            body: "Tap a swatch under the page. Double-tap one to mix your own shade, and swipe the swatches for more palettes.",
            symbol: "paintpalette"
        ) {
            PKDrawing(strokes:
                StrokeFactory.flower(at: CGPoint(x: 260, y: 600), size: 90, petal: 0xE6394A, stem: 0x4E8A5E)
                + StrokeFactory.flower(at: CGPoint(x: 500, y: 560), size: 110, petal: 0x8E5CF7, stem: 0x4E8A5E)
            )
        },
        TutorialStep(
            id: "undo",
            title: "Undo anything",
            body: "Made a wobble? Tap the curved arrow at the top to step back, as many times as you need. The other arrow brings it back.",
            symbol: "arrow.uturn.backward"
        ) {
            let ink: UInt32 = 0x1C1A17
            return PKDrawing(strokes: [
                StrokeFactory.box(CGRect(x: 120, y: 540, width: 180, height: 110), color: ink),
                StrokeFactory.box(CGRect(x: 470, y: 540, width: 180, height: 110), color: ink),
                StrokeFactory.box(CGRect(x: 295, y: 760, width: 180, height: 110), color: 0xC2553A),
            ] + StrokeFactory.arrow(from: CGPoint(x: 305, y: 595), to: CGPoint(x: 462, y: 595), color: ink)
              + StrokeFactory.arrow(from: CGPoint(x: 560, y: 660), to: CGPoint(x: 440, y: 752), color: ink))
        },
        TutorialStep(
            id: "photos",
            title: "Add a photo",
            body: "Tap the photo button to place a picture from your library. Drag it, pinch to size it, then draw right on top.",
            symbol: "photo.on.rectangle"
        ) {
            PKDrawing(strokes: [
                StrokeFactory.box(CGRect(x: 200, y: 520, width: 368, height: 260), color: 0x8A857B),
                StrokeFactory.stroke(StrokeFactory.line(from: CGPoint(x: 200, y: 780), to: CGPoint(x: 330, y: 640)), ink: .pencil, color: 0x8A857B, width: 4),
                StrokeFactory.stroke(StrokeFactory.line(from: CGPoint(x: 330, y: 640), to: CGPoint(x: 568, y: 780)), ink: .pencil, color: 0x8A857B, width: 4),
                StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 480, y: 590), radius: 28), ink: .watercolor, color: 0xE8A030, width: 14),
            ])
        },
        TutorialStep(
            id: "share",
            title: "Share what you make",
            body: "Tap the share button at the top to send this page as an image, or the whole journal as a PDF. Everything stays on your phone until you do.",
            symbol: "square.and.arrow.up"
        ) {
            PKDrawing(strokes: StrokeFactory.arrow(from: CGPoint(x: 384, y: 860), to: CGPoint(x: 384, y: 560), color: 0xE8A030)
                + [StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 384, y: 700), radius: 190), ink: .crayon, color: 0x2F5D50, width: 10)])
        },
    ]

    static func step(_ id: String?) -> TutorialStep? {
        steps.first { $0.id == id }
    }
}
