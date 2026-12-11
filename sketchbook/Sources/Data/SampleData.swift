import PencilKit
import SwiftData

/// "Load sample data" in Settings: three filled journals so every screen has something to show.
enum SampleData {
    static func load(in context: ModelContext, model: AppModel) {
        JournalStore.ensureTutorial(in: context)

        let sketches = JournalStore.makeJournal(title: "Weekend Sketches", coverID: "cover-leaves", band: 0x2F5D50, template: .plain, firstPage: false, in: context)
        JournalStore.addPage(to: sketches, drawing: PKDrawing(strokes:
            StrokeFactory.flower(at: CGPoint(x: 240, y: 360), size: 100, petal: 0xE6394A, stem: 0x4E8A5E)
            + StrokeFactory.flower(at: CGPoint(x: 520, y: 420), size: 80, petal: 0xF2844B, stem: 0x4E8A5E)
            + StrokeFactory.flower(at: CGPoint(x: 380, y: 520), size: 120, petal: 0x8E5CF7, stem: 0x6F7D4F)
        ), in: context)
        JournalStore.addPage(to: sketches, prompt: PromptConfig.prompts[0], drawing: PKDrawing(strokes: [
            StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 384, y: 420), radius: 150), ink: .fountainPen, color: 0x1C1A17, width: 5),
            StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 384, y: 420), radius: 120), ink: .watercolor, color: 0x2F6FA8, width: 30),
            StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 580, y: 420), radius: 60), ink: .fountainPen, color: 0x1C1A17, width: 5),
        ]), in: context)
        JournalStore.addPage(to: sketches, in: context)

        let notes = JournalStore.makeJournal(title: "Project Notes", coverID: "cover-shapes", band: 0x1C1A17, template: .grid, firstPage: false, in: context)
        JournalStore.addPage(to: notes, drawing: PKDrawing(strokes: [
            StrokeFactory.box(CGRect(x: 96, y: 160, width: 224, height: 128), color: 0x1C1A17),
            StrokeFactory.box(CGRect(x: 448, y: 160, width: 224, height: 128), color: 0x1C1A17),
            StrokeFactory.box(CGRect(x: 272, y: 448, width: 224, height: 128), color: 0xC2553A),
            StrokeFactory.stroke(StrokeFactory.line(from: CGPoint(x: 96, y: 700), to: CGPoint(x: 672, y: 700)), ink: .marker, color: 0xF2D35B, width: 26),
        ] + StrokeFactory.arrow(from: CGPoint(x: 330, y: 224), to: CGPoint(x: 440, y: 224), color: 0x1C1A17)
          + StrokeFactory.arrow(from: CGPoint(x: 560, y: 300), to: CGPoint(x: 470, y: 440), color: 0x1C1A17)), in: context)
        JournalStore.addPage(to: notes, in: context)

        let travel = JournalStore.makeJournal(title: "Seaside Trip", coverID: "cover-waves", band: 0x23395B, template: .dots, firstPage: false, in: context)
        JournalStore.addPage(to: travel, drawing: PKDrawing(strokes: (0..<5).map { row in
            StrokeFactory.stroke(
                StrokeFactory.wave(from: CGPoint(x: 80, y: 480 + CGFloat(row) * 70), length: 608, amplitude: 18, waves: 4),
                ink: row.isMultiple(of: 2) ? .watercolor : .fountainPen,
                color: row.isMultiple(of: 2) ? 0x2BB3A3 : 0x23395B,
                width: row.isMultiple(of: 2) ? 22 : 5
            )
        } + [StrokeFactory.stroke(StrokeFactory.circle(center: CGPoint(x: 560, y: 260), radius: 70), ink: .crayon, color: 0xF7C548, width: 16)]), in: context)

        if model.profileName.isEmpty { model.profileName = "Sam" }
        model.surveyDone = true
        try? context.save()
    }
}
