import SwiftData
import SwiftUI

/// The coloring screen. Top bar, the page on its desk, then the shade slider, swatches and tools.
/// It opens a library page, a saved work, an imported picture or a blank sheet, and saves into
/// My Work when it closes or the app goes to the background.
struct CanvasView: View {
    let request: CanvasRequest

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CustomPalette.createdAt, order: .reverse) private var custom: [CustomPalette]

    @State private var engine: CanvasEngine?
    @State private var viewport = CanvasViewport()
    @State private var work: Artwork?
    @State private var pageID = ColoringPage.blankID
    @State private var title = ""
    @State private var loadFailed = false
    @State private var sheet: CanvasSheet?
    @State private var base = PaletteConfig.palettes[0].paints[3]
    @State private var shade = 0.5
    @State private var isSampling = false
    @State private var showsFinish = false
    @State private var showsTutorial = false
    @State private var showsUndoTip = false
    @State private var preview: CGImage?
    @State private var exportURL: URL?
    @State private var notice: Notice?

    private var palette: ColorPalette {
        PaletteConfig.palette(id: model.activePaletteID)
            ?? custom.map(\.palette).first { $0.id == model.activePaletteID }
            ?? PaletteConfig.palettes[0]
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if let engine {
                canvas(engine)
                    .transition(.opacity)
            } else if loadFailed {
                ContentUnavailableView {
                    Label("This page did not open", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("Close it and try again.")
                } actions: {
                    Button("Close") { dismiss() }
                }
            } else {
                ProgressView()
            }
            if showsFinish, let work {
                FinishView(
                    preview: preview,
                    exportURL: exportURL,
                    work: work,
                    onKeepColoring: { showsFinish = false },
                    onClose: { dismiss() }
                )
                .transition(.opacity)
            }
            if showsTutorial {
                TutorialCard {
                    showsTutorial = false
                    model.tutorialSeen = true
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: showsFinish)
        .animation(Motion.step, value: showsTutorial)
        .animation(Motion.step, value: engine == nil)
        .task { load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { save() }
        }
        .noticeAlert($notice)
    }

    // MARK: Layout

    private func canvas(_ engine: CanvasEngine) -> some View {
        VStack(spacing: 0) {
            CanvasTopBar(
                engine: engine,
                activeSheet: sheet,
                onClose: close,
                onOptions: { sheet = .options },
                onUndo: {
                    engine.undo()
                    if !model.undoTipSeen, model.twoFingerUndo { showsUndoTip = true }
                },
                onMenu: {
                    prepareExport()
                    sheet = .menu
                }
            )
            ZStack(alignment: .top) {
                Theme.well
                CanvasSurface(
                    engine: engine,
                    viewport: viewport,
                    twoFingerUndo: model.twoFingerUndo,
                    onSample: isSampling ? { point in
                        if let picked = engine.sample(at: point) { pick(picked) }
                        isSampling = false
                    } : nil
                )
                if !reduceMotion {
                    FillRipple(color: engine.color.color, trigger: engine.fills)
                        .offset(viewport.deskOffset(engine.lastFillPoint, pageSide: CanvasEngine.side))
                        .frame(maxHeight: .infinity)
                }
                if isSampling {
                    samplingBanner
                        .padding(.top, Theme.Spacing.sm)
                        .transition(.opacity)
                }
                if showsUndoTip {
                    UndoTip {
                        showsUndoTip = false
                        model.undoTipSeen = true
                    }
                    .padding(.top, Theme.Spacing.md)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .animation(Motion.step, value: isSampling)
            .animation(Motion.step, value: showsUndoTip)

            VStack(spacing: Theme.Spacing.xxs) {
                ShadeSlider(base: base, position: $shade)
                SwatchRow(paints: palette.paints, selected: base, onPick: pick)
                ToolRow(
                    engine: engine,
                    activeSheet: sheet,
                    onColors: { sheet = .colors },
                    onBrush: { sheet = .brush }
                )
            }
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
        }
        .sheet(item: $sheet) { item in
            switch item {
            case .colors:
                ColorSheet(engine: engine, base: $base) {
                    sheet = nil
                    isSampling = true
                }
            case .options:
                CanvasOptionsSheet(engine: engine)
            case .brush:
                BrushSheet(engine: engine)
            case .menu:
                CanvasMenuSheet(shareURL: exportURL, title: title) {
                    showsTutorial = true
                }
            }
        }
        .onChange(of: base) { _, _ in
            shade = 0.5
            engine.color = base
        }
        .onChange(of: shade) { _, position in
            engine.color = base.shaded(position)
        }
        .onChange(of: engine.fills) { _, _ in model.remember(engine.color) }
        .onChange(of: engine.strokes) { _, _ in
            if engine.tool == .brush { model.remember(engine.color) }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: engine.fills)
        .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: engine.rewinds)
        .sensoryFeedback(.selection, trigger: engine.tool)
        .sensoryFeedback(.selection, trigger: base)
    }

    private var samplingBanner: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Label("Tap anywhere to sample the color", systemImage: "eyedropper")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
            Button("Cancel") { isSampling = false }
                .font(Theme.Typeface.callout.weight(.semibold))
                .frame(minHeight: Theme.Size.tap)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.surface, in: .capsule)
        .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
    }

    // MARK: Actions

    private func pick(_ paint: Paint) {
        if paint == base {
            // Tapping the picked swatch again puts the shade back to the color itself.
            shade = 0.5
            engine?.color = paint
        } else {
            base = paint
        }
    }

    private func load() {
        guard engine == nil else { return }
        var ink: InkLayer?
        var paint: CGImage?
        var outline = Paint.black
        var startsDirty = false
        var startTool = CanvasTool.fill

        switch request.source {
        case .page(let page):
            pageID = page.id
            title = page.title
            ink = PageArt.image(for: page.id).flatMap { InkLayer(image: $0, side: CanvasEngine.side) }
        case .work(let id):
            let descriptor = FetchDescriptor<Artwork>(predicate: #Predicate { $0.id == id })
            guard let saved = try? context.fetch(descriptor).first else { break }
            work = saved
            pageID = saved.pageID
            title = saved.title
            outline = saved.outline
            paint = WorkStore.paint(for: id)
            switch saved.pageID {
            case ColoringPage.importedID:
                ink = WorkStore.ink(for: id).flatMap { InkLayer(image: $0, side: CanvasEngine.side) }
            case ColoringPage.blankID:
                ink = InkLayer(blankSide: CanvasEngine.side)
                startTool = .brush
            default:
                ink = PageArt.image(for: saved.pageID).flatMap { InkLayer(image: $0, side: CanvasEngine.side) }
            }
        case .imported(let image):
            pageID = ColoringPage.importedID
            title = "Imported picture"
            ink = InkLayer(image: image, side: CanvasEngine.side)
            startsDirty = true
        case .blank:
            pageID = ColoringPage.blankID
            title = "Blank canvas"
            ink = InkLayer(blankSide: CanvasEngine.side)
            startTool = .brush
        }

        base = palette.paints.first ?? base
        guard let ink, let made = CanvasEngine(ink: ink, color: base, existingPaint: paint) else {
            loadFailed = true
            return
        }
        made.outline = outline
        made.lineMode = model.lineMode
        made.tool = startTool
        made.markSaved()
        if startsDirty { made.markDirty() }
        engine = made
        if !model.tutorialSeen { showsTutorial = true }
    }

    private func close() {
        save()
        if work != nil {
            prepareExport()
            showsFinish = true
        } else {
            dismiss()
        }
    }

    /// Writes the page into My Work. A page that was opened and never touched is not saved.
    private func save() {
        guard let engine, engine.isDirty, let paint = engine.paintSnapshot(),
              let thumbnail = engine.composite(side: WorkStore.thumbnailPixels) else { return }
        let target = work ?? Artwork(pageID: pageID, title: title)
        do {
            try WorkStore.save(
                id: target.id,
                paint: paint,
                ink: pageID == ColoringPage.importedID ? engine.ink.grayImage() : nil,
                thumbnail: thumbnail
            )
        } catch {
            notice = Notice(title: "Could not save", message: "Your picture was not saved. Free up some space and try again.")
            return
        }
        if work == nil {
            context.insert(target)
            work = target
        }
        target.updatedAt = .now
        target.revision += 1
        target.outlineHex = Int(engine.outline.hex)
        engine.markSaved()
    }

    private func prepareExport() {
        guard let engine else { return }
        preview = engine.composite(side: 900)
        exportURL = engine.composite().flatMap { WorkStore.exportFile($0, named: title) }
    }
}
