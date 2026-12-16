import PhotosUI
import SwiftData
import SwiftUI

/// The full-screen drawing studio: the page in the middle, swatches and tools below.
/// Swipe in from either edge to turn the page.
struct CanvasView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var controller: CanvasController
    @State private var showsPaywall = false
    @State private var showsPhotoPicker = false
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var shared: SharedFile?
    @State private var toast: Toast?
    @State private var noteFolded = false
    @State private var confirmsDeletePage = false

    init(journal: Journal, pageIndex: Int, context: ModelContext) {
        _controller = State(initialValue: CanvasController(journal: journal, pageIndex: pageIndex, context: context))
    }

    var body: some View {
        VStack(spacing: 0) {
            CanvasTopBar(
                controller: controller,
                canAddPhotos: model.entitled,
                onClose: close,
                onShareImage: shareImage,
                onSharePDF: sharePDF,
                onSaveToPhotos: saveToPhotos,
                onAddPhoto: addPhoto,
                onDeletePage: { confirmsDeletePage = true }
            )
            pageArea
            VStack(spacing: Theme.Spacing.xs) {
                PaletteRow(controller: controller, canCustomize: model.entitled) { showsPaywall = true }
                ToolTray(controller: controller, canUse: model.canUse) { _ in showsPaywall = true }
            }
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.studioDrawer)
            .overlay(alignment: .top) {
                Rectangle().fill(.white.opacity(0.06)).frame(height: 1)
            }
            // The tools run off the bottom edge like a tray of real pens.
            .ignoresSafeArea(edges: .bottom)
            .padding(.top, Theme.Spacing.xs)
        }
        .background(Theme.studio.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .toast($toast)
        .paywallCover($showsPaywall)
        .sheet(item: $shared) { file in
            ShareSheet(url: file.url)
                .presentationDetents([.medium, .large])
        }
        .photosPicker(isPresented: $showsPhotoPicker, selection: $pickedPhoto, matching: .images)
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    controller.addPhoto(data)
                }
                pickedPhoto = nil
            }
        }
        .onChange(of: controller.page?.id) { noteFolded = false }
        .confirmationDialog("Delete this page?", isPresented: $confirmsDeletePage, titleVisibility: .visible) {
            Button("Delete page", role: .destructive, action: deletePage)
        } message: {
            Text("The ink and photos on it go too. This cannot be undone.")
        }
        .sensoryFeedback(.impact(weight: .light), trigger: controller.pageIndex)
        .onDisappear { controller.flush() }
    }

    private var pageArea: some View {
        ZStack(alignment: .top) {
            PencilCanvas(controller: controller, twoFingerUndo: model.twoFingerUndo)
                .id(controller.page?.id)
                .transition(pageTransition)
            if controller.isAdjustingPhotos {
                PhotoAdjustOverlay(controller: controller)
                    .transition(.opacity)
            } else {
                edgeStrips
                note
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .clipped()
        .animation(reduceMotion ? Motion.quick : Motion.page, value: controller.page?.id)
        .animation(Motion.quick, value: controller.isAdjustingPhotos)
        .accessibilityElement(children: .contain)
        .accessibilityAction(named: "Next page") { controller.turn(by: 1) }
        .accessibilityAction(named: "Previous page") { controller.turn(by: -1) }
    }

    private var pageTransition: AnyTransition {
        guard !reduceMotion else { return .opacity }
        return controller.turnDirection > 0
            ? .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading))
            : .asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .trailing))
    }

    @ViewBuilder
    private var note: some View {
        if let step = TutorialConfig.step(controller.page?.tutorialStepID) {
            PageNoteCard(symbol: step.symbol, eyebrow: "How to", title: step.title, message: step.body, isFolded: $noteFolded)
        } else if let prompt = controller.page?.prompt {
            let isWorkbook = controller.journal.kind == .workbook
            PageNoteCard(symbol: isWorkbook ? "book.pages" : "sun.max", eyebrow: isWorkbook ? "Exercise" : "Today's prompt", title: prompt, isFolded: $noteFolded)
        }
    }

    /// Thin strips at the page edges: a swipe inward turns the page.
    private var edgeStrips: some View {
        HStack {
            edge(direction: -1)
            Spacer()
            edge(direction: 1)
        }
    }

    private func edge(direction: Int) -> some View {
        Color.clear
            .frame(width: 22)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 16).onEnded { value in
                let inward = direction > 0 ? -value.translation.width : value.translation.width
                guard inward > 50 else { return }
                if direction > 0, !controller.hasNextPage {
                    controller.addPage()
                } else {
                    controller.turn(by: direction)
                }
            })
            .accessibilityHidden(true)
    }

    // MARK: Actions

    private func close() {
        controller.endPhotoAdjust()
        controller.flush()
        dismiss()
    }

    private func addPhoto() {
        if model.entitled {
            showsPhotoPicker = true
        } else {
            showsPaywall = true
        }
    }

    private func shareImage() {
        guard let image = controller.pageImage(paper: model.exportWithPaper),
              let data = image.pngData(),
              let url = PageRenderer.temporaryFile(named: PageRenderer.fileName("\(controller.journal.title) page \(controller.pageIndex + 1)", suffix: "png"), data: data)
        else { return }
        shared = SharedFile(url: url)
    }

    private func sharePDF() {
        let data = controller.journalPDF(paper: model.exportWithPaper)
        guard let url = PageRenderer.temporaryFile(named: PageRenderer.fileName(controller.journal.title, suffix: "pdf"), data: data) else { return }
        shared = SharedFile(url: url)
    }

    private func saveToPhotos() {
        guard let image = controller.pageImage(paper: model.exportWithPaper) else { return }
        Task {
            let saved = await PhotoSaver.save(image)
            toast = saved
                ? Toast(symbol: "checkmark.circle.fill", text: "Saved to Photos")
                : Toast(symbol: "exclamationmark.triangle", text: "Allow Photos access in Settings to save")
        }
    }

    private func deletePage() {
        guard let page = controller.page else { return }
        let journal = controller.journal
        let wasLast = controller.pageIndex == journal.pages.count - 1
        controller.flush()
        JournalStore.delete(page, in: modelContext)
        try? modelContext.save()
        // A journal always keeps one page.
        if journal.pages.isEmpty {
            JournalStore.addPage(to: journal, in: modelContext)
            try? modelContext.save()
        }
        controller.turn(by: wasLast && controller.pageIndex > 0 ? -1 : 0)
        toast = Toast(symbol: "trash", text: "Page deleted")
    }
}
