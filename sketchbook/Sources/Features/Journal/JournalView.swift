import PhotosUI
import SwiftData
import SwiftUI

/// A journal opened: its pages in a grid. Tap a page to draw; long-press for page actions.
struct JournalView: View {
    let journal: Journal
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Journal.sortIndex) private var allJournals: [Journal]
    @State private var canvasRequest: CanvasRequest?
    @State private var showsPaywall = false
    @State private var photoTarget: Page?
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var movingPage: Page?
    @State private var deletingPage: Page?
    @State private var showsCustomize = false
    @State private var toast: Toast?
    @State private var showsPhotoPicker = false
    @State private var showsDeleteDialog = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                ForEach(Array(journal.sortedPages.enumerated()), id: \.element.id) { offset, page in
                    Button { canvasRequest = CanvasRequest(journal: journal, pageIndex: offset) } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            PageThumbnail(page: page)
                            Text(label(for: page, offset: offset))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(PressStyle())
                    .contextMenu { pageMenu(page) }
                    .accessibilityLabel("Page \(offset + 1)")
                    .accessibilityValue(page.prompt ?? (page.isBlank ? "Blank" : ""))
                    .accessibilityHint("Opens the page to draw")
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96)))
                }
                Button(action: addPage) {
                    VStack(spacing: Theme.Spacing.xs) {
                        RoundedRectangle(cornerRadius: Theme.Radius.small)
                            .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                            .aspectRatio(3 / 4, contentMode: .fit)
                            .overlay {
                                Image(systemName: "plus")
                                    .font(.system(size: 28, weight: .medium))
                                    .foregroundStyle(Theme.secondary)
                            }
                        Text("New page")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .buttonStyle(PressStyle())
            }
            .padding(Theme.Spacing.gutter)
            .animation(reduceMotion ? nil : Motion.step, value: journal.pages.count)
        }
        .background(Theme.background)
        .navigationTitle(journal.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Customize", systemImage: "paintbrush") { showsCustomize = true }
            }
        }
        .fullScreenCover(item: $canvasRequest) { request in
            CanvasView(journal: request.journal, pageIndex: request.pageIndex, context: context)
                .dynamicTypeSize(...Theme.typeLimit)
        }
        .sheet(isPresented: $showsCustomize) { CustomizeJournalSheet(journal: journal).dynamicTypeSize(...Theme.typeLimit) }
        .sheet(item: $movingPage) { page in
            MovePageSheet(page: page, journals: allJournals.filter { $0.id != journal.id && $0.kind != .tutorial }) { target in
                JournalStore.move(page, to: target)
                try? context.save()
                movingPage = nil
                toast = Toast(symbol: "arrow.right.doc.on.clipboard", text: "Moved to \(target.title)")
            }
            .dynamicTypeSize(...Theme.typeLimit)
        }
        .photosPicker(isPresented: $showsPhotoPicker, selection: $pickedPhoto, matching: .images)
        .onChange(of: pickedPhoto) { _, item in
            guard let item, let page = photoTarget else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    JournalStore.addPhoto(data, to: page, in: context)
                    try? context.save()
                    toast = Toast(symbol: "photo", text: "Photo added. Open the page to place it")
                }
                pickedPhoto = nil
                photoTarget = nil
            }
        }
        .confirmationDialog("Delete this page?", isPresented: $showsDeleteDialog, titleVisibility: .visible, presenting: deletingPage) { page in
            Button("Delete page", role: .destructive) {
                JournalStore.delete(page, in: context)
                try? context.save()
                // A journal always keeps one page.
                if journal.pages.isEmpty {
                    JournalStore.addPage(to: journal, in: context)
                    try? context.save()
                }
            }
        }
        .paywallCover($showsPaywall)
        .toast($toast)
    }

    private func label(for page: Page, offset: Int) -> String {
        if let step = TutorialConfig.step(page.tutorialStepID) { return step.title }
        return page.prompt ?? "Page \(offset + 1)"
    }

    @ViewBuilder
    private func pageMenu(_ page: Page) -> some View {
        Button(model.entitled ? "Import image" : "Import image (Pro)", systemImage: "photo.badge.plus") {
            if model.entitled {
                photoTarget = page
                showsPhotoPicker = true
            } else {
                showsPaywall = true
            }
        }
        Button("Duplicate", systemImage: "plus.square.on.square") {
            JournalStore.duplicate(page, in: context)
            try? context.save()
        }
        Button("Move to…", systemImage: "arrow.right.doc.on.clipboard") { movingPage = page }
        Menu("Page ruling", systemImage: "squareshape.split.3x3") {
            ForEach(PageTemplate.allCases) { template in
                Button(template.title, systemImage: page.template == template ? "checkmark" : template.symbol) {
                    page.template = template
                    JournalStore.refreshThumbnail(page)
                }
            }
        }
        Divider()
        Button("Delete page", systemImage: "trash", role: .destructive) {
            deletingPage = page
            showsDeleteDialog = true
        }
    }

    private func addPage() {
        let page = JournalStore.addPage(to: journal, in: context)
        try? context.save()
        canvasRequest = CanvasRequest(journal: journal, pageIndex: page.index)
    }
}
