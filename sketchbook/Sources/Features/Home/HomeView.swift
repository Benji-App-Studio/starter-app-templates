import SwiftData
import SwiftUI

/// The desk: a shelf of journals you swipe through, the Workbooks tile at the end, and today's
/// card underneath. Tap a journal to open its pages.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: [SortDescriptor(\Journal.sortIndex), SortDescriptor(\Journal.createdAt)]) private var journals: [Journal]
    @State private var path: [HomeRoute] = []
    @State private var focused: ShelfItem?
    @State private var sheet: HomeSheet?
    @State private var showsPaywall = false
    @State private var canvasRequest: CanvasRequest?
    @State private var confirmsDelete = false
    @State private var shared: SharedFile?
    @State private var toast: Toast?
    @State private var deletions = 0
    @Namespace private var zoom

    private var shelf: [Journal] {
        journals.filter { $0.kind != .tutorial || model.showsStartHere }
    }

    private var focusedJournal: Journal? {
        guard case .journal(let id) = focused else { return nil }
        return journals.first { $0.id == id }
    }

    private var countedJournals: Int {
        journals.filter { $0.kind == .user }.count
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: Theme.Spacing.md)
                carousel
                caption
                    .padding(.top, Theme.Spacing.lg)
                Spacer(minLength: Theme.Spacing.md)
                actions
                card
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .background(Theme.desk.ignoresSafeArea())
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self, destination: destination)
        }
        .toast($toast)
        .sheet(item: $sheet) { sheetContent($0).dynamicTypeSize(...Theme.typeLimit) }
        .sheet(item: $shared) { file in
            ShareSheet(url: file.url)
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(item: $canvasRequest) { request in
            CanvasView(journal: request.journal, pageIndex: request.pageIndex, context: context)
                .dynamicTypeSize(...Theme.typeLimit)
        }
        .paywallCover($showsPaywall)
        .confirmationDialog("Delete \(focusedJournal?.title ?? "this journal")?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete journal", role: .destructive, action: deleteFocused)
        } message: {
            Text("All of its pages go too. This cannot be undone.")
        }
        .sensoryFeedback(.selection, trigger: focused)
        .sensoryFeedback(.warning, trigger: deletions)
        .onAppear {
            JournalStore.ensureTutorial(in: context)
            JournalStore.releasePrivateJournalsWithoutCode(in: context)
            focusFirstJournal()
        }
        .onChange(of: shelf.map(\.id)) { old, new in
            // Journals removed elsewhere (Delete my data, which also remakes Start Here) leave the
            // shelf parked on Workbooks, so land back on the first journal.
            if !Set(old).isSubset(of: Set(new)), focused == .workbooks, let first = shelf.first {
                focused = .journal(first.id)
            }
            focusFirstJournal()
        }
    }

    // MARK: Layout

    private var topBar: some View {
        HStack(spacing: Theme.Spacing.xs) {
            CircleButton(systemImage: "books.vertical", label: "Your journals", style: .desk) { sheet = .library }
            CircleButton(systemImage: "questionmark", label: "How to use", style: .desk) { path.append(.howTo) }
            Spacer()
            Text(AppConfig.name)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.deskInk)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            CircleButton(systemImage: "magnifyingglass", label: "Search", style: .desk) { sheet = .search }
            CircleButton(systemImage: "line.3.horizontal", label: "Settings", style: .desk) { sheet = .settings }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
    }

    private var carousel: some View {
        GeometryReader { proxy in
            let side = max(0, (proxy.size.width - Theme.Size.coverWidth) / 2)
            let still = reduceMotion
            ScrollView(.horizontal) {
                LazyHStack(spacing: Theme.Spacing.section) {
                    ForEach(shelf) { journal in
                        Button { open(journal) } label: {
                            JournalCover(coverID: journal.coverID, band: journal.band, isLocked: journal.isPrivate && !model.privateUnlocked)
                        }
                        .buttonStyle(PressStyle())
                        .matchedTransitionSource(id: journal.id, in: zoom)
                        .scrollTransition(.interactive) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity || still ? 1 : 0.86)
                                .opacity(phase.isIdentity ? 1 : 0.75)
                        }
                        .id(ShelfItem.journal(journal.id))
                        .accessibilityLabel(journal.title)
                        .accessibilityValue(journal.isPrivate ? "Private" : journal.pages.count == 1 ? "1 page" : "\(journal.pages.count) pages")
                        .accessibilityHint("Opens the journal")
                    }
                    Button { path.append(.workbooks) } label: { WorkbooksTile() }
                        .buttonStyle(PressStyle())
                        .scrollTransition(.interactive) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity || still ? 1 : 0.86)
                                .opacity(phase.isIdentity ? 1 : 0.75)
                        }
                        .id(ShelfItem.workbooks)
                        .accessibilityLabel("Workbooks")
                        .accessibilityHint("Opens drawing workbooks")
                }
                .scrollTargetLayout()
                .frame(height: proxy.size.height)
            }
            .scrollIndicators(.hidden)
            // The covers' shadows fall outside the shelf; let them show instead of cutting them off.
            .scrollClipDisabled()
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focused, anchor: .center)
            .contentMargins(.horizontal, side, for: .scrollContent)
        }
        .frame(height: Theme.Size.coverWidth * 4 / 3 + Theme.Spacing.xl)
    }

    private var caption: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(focusedJournal?.title ?? "Workbooks")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.deskInk)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
            // Side by side when they fit, one under the other when they don't.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.md) { captionLabels }
                VStack(spacing: Theme.Spacing.xxs) { captionLabels }
            }
            .font(Theme.Typeface.subheadline)
            .foregroundStyle(Theme.deskSecondary)
            .contentTransition(.opacity)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .animation(Motion.quick, value: focused)
        .accessibilityElement(children: .combine)
    }

    private var captionLabels: some View {
        ForEach(captionDetails, id: \.text) { detail in
            Label(detail.text, systemImage: detail.symbol)
                .labelStyle(CaptionLabelStyle())
        }
    }

    /// The small lines under the title: page count and last edit, or what Workbooks holds.
    private var captionDetails: [(symbol: String, text: String)] {
        guard let journal = focusedJournal else {
            return [("book.pages", "\(WorkbookConfig.workbooks.count) short drawing courses")]
        }
        let pages = journal.pages.count == 1 ? "1 page" : "\(journal.pages.count) pages"
        // At accessibility sizes the screen has no room for a second line, so the page count stands alone.
        if dynamicTypeSize.isAccessibilitySize { return [("scribble", pages)] }
        let edited = journal.updatedAt.formatted(.relative(presentation: .named))
        return [("scribble", pages), ("clock", "Edited \(edited)")]
    }

    private var actions: some View {
        HStack(spacing: Theme.Spacing.md) {
            Menu {
                if let journal = focusedJournal {
                    Button("Customize journal", systemImage: "paintbrush") {
                        if !needsUnlock(journal) { sheet = .customize(journal.id) }
                    }
                    if journal.kind != .tutorial {
                        Button(journal.isPrivate ? "Make public" : "Make private", systemImage: journal.isPrivate ? "lock.open" : "lock") {
                            togglePrivate(journal)
                        }
                    }
                }
            } label: {
                deskIcon("ellipsis", label: "Journal options")
            }
            .disabled(focusedJournal == nil)
            .opacity(focusedJournal == nil ? 0.4 : 1)
            Button { shareFocused() } label: { deskIcon("square.and.arrow.up", label: "Share journal as PDF") }
                .disabled(focusedJournal == nil)
                .opacity(focusedJournal == nil ? 0.4 : 1)
            Button { deleteTapped() } label: { deskIcon("trash", label: focusedJournal?.kind == .tutorial ? "Hide Start Here" : "Delete journal") }
                .disabled(focusedJournal == nil)
                .opacity(focusedJournal == nil ? 0.4 : 1)
            Spacer()
            Button(action: newJournal) {
                Label("New journal", systemImage: "plus")
                    .labelStyle(NewJournalLabelStyle(compact: dynamicTypeSize.isAccessibilitySize))
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tap)
                    .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("New journal")
        }
        .buttonStyle(PressStyle())
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func deskIcon(_ symbol: String, label: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Theme.deskInk)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            .background(Theme.deskRaised, in: .circle)
            .accessibilityLabel(label)
    }

    @ViewBuilder
    private var card: some View {
        if model.surveyDone {
            HomeCard(symbol: "sun.max", eyebrow: "Today's prompt", title: PromptConfig.prompt(), actionTitle: "Draw", action: drawPrompt)
        } else {
            HomeCard(symbol: "sparkles", eyebrow: "Two quick questions", title: "Set up \(AppConfig.name) for how you draw", actionTitle: "Start") { sheet = .survey }
        }
    }

    /// Lands on the first journal when nothing is focused or the focused one was deleted.
    private func focusFirstJournal() {
        if case .journal(let id)? = focused, shelf.contains(where: { $0.id == id }) { return }
        if focused == .workbooks { return }
        guard let first = shelf.first else { return }
        focused = .journal(first.id)
    }

    // MARK: Destinations

    @ViewBuilder
    private func destination(_ route: HomeRoute) -> some View {
        switch route {
        case .journal(let id):
            if let journal = journals.first(where: { $0.id == id }) {
                JournalView(journal: journal)
                    .navigationTransition(.zoom(sourceID: id, in: zoom))
            }
        case .workbooks:
            WorkbooksView { journal in
                focused = .journal(journal.id)
                path = [.journal(journal.id)]
            }
        case .howTo:
            HowToView { openTutorial() }
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: HomeSheet) -> some View {
        switch sheet {
        case .library:
            JournalsListSheet(journals: shelf, isUnlocked: model.privateUnlocked) { journal in
                self.sheet = nil
                focused = .journal(journal.id)
                open(journal)
            }
        case .search:
            SearchSheet(journals: journals.filter { !$0.isPrivate || model.privateUnlocked }) { journal, pageIndex in
                self.sheet = nil
                canvasRequest = CanvasRequest(journal: journal, pageIndex: pageIndex)
            }
        case .settings:
            SettingsView()
        case .survey:
            SurveySheet { journal in
                self.sheet = nil
                withAnimation(Motion.step) { focused = .journal(journal.id) }
                toast = Toast(symbol: "checkmark.circle.fill", text: "\(journal.title) is ready")
            }
        case .customize(let id):
            if let journal = journals.first(where: { $0.id == id }) {
                CustomizeJournalSheet(journal: journal)
            }
        case .unlock(let id):
            PasscodeSheet(mode: .unlock) {
                model.privateUnlocked = true
                self.sheet = nil
                path.append(.journal(id))
            }
        }
    }

    // MARK: Actions

    private func open(_ journal: Journal) {
        if journal.isPrivate && !model.privateUnlocked {
            sheet = .unlock(journal.id)
        } else {
            path.append(.journal(journal.id))
        }
    }

    private func openTutorial() {
        model.showsStartHere = true
        guard let tutorial = journals.first(where: { $0.kind == .tutorial }) else { return }
        canvasRequest = CanvasRequest(journal: tutorial, pageIndex: 0)
    }

    private func newJournal() {
        guard model.canMakeJournal(count: countedJournals) else {
            showsPaywall = true
            return
        }
        let journal = JournalStore.makeJournal(
            title: "Journal \(countedJournals + 1)",
            coverID: CoverConfig.cover(after: countedJournals + 1),
            band: CoverConfig.band(after: countedJournals + 1),
            template: model.defaultTemplate,
            in: context
        )
        try? context.save()
        withAnimation(reduceMotion ? nil : Motion.step) { focused = .journal(journal.id) }
        sheet = .customize(journal.id)
    }

    private func togglePrivate(_ journal: Journal) {
        guard !needsUnlock(journal) else { return }
        guard model.entitled || journal.isPrivate else {
            showsPaywall = true
            return
        }
        guard PasscodeStore.isSet else {
            toast = Toast(symbol: "lock", text: "Set a code in Settings › Private Journals first")
            return
        }
        journal.isPrivate.toggle()
        model.privateUnlocked = false
        toast = Toast(symbol: journal.isPrivate ? "lock.fill" : "lock.open", text: journal.isPrivate ? "\(journal.title) is private" : "\(journal.title) is public")
    }

    /// A private journal asks for the code before it can be shared, changed or deleted.
    private func needsUnlock(_ journal: Journal) -> Bool {
        guard journal.isPrivate, !model.privateUnlocked else { return false }
        sheet = .unlock(journal.id)
        return true
    }

    private func shareFocused() {
        guard let journal = focusedJournal, !needsUnlock(journal) else { return }
        let data = PageRenderer.pdfData(for: journal.sortedPages, paper: model.exportWithPaper)
        guard let url = PageRenderer.temporaryFile(named: PageRenderer.fileName(journal.title, suffix: "pdf"), data: data) else { return }
        shared = SharedFile(url: url)
    }

    private func deleteTapped() {
        guard let journal = focusedJournal, !needsUnlock(journal) else { return }
        if journal.kind == .tutorial {
            model.showsStartHere = false
            focused = shelf.first.map { .journal($0.id) } ?? .workbooks
            toast = Toast(symbol: "eye.slash", text: "Start Here hidden. Bring it back in How to Use")
        } else {
            confirmsDelete = true
        }
    }

    private func deleteFocused() {
        guard let journal = focusedJournal else { return }
        let index = shelf.firstIndex { $0.id == journal.id } ?? 0
        JournalStore.delete(journal, in: context)
        try? context.save()
        deletions += 1
        let remaining = shelf.filter { $0.id != journal.id }
        withAnimation(reduceMotion ? nil : Motion.step) {
            focused = remaining.isEmpty ? .workbooks : .journal(remaining[min(index, remaining.count - 1)].id)
        }
        toast = Toast(symbol: "trash", text: "Journal deleted")
    }

    /// Today's prompt goes on a new page of the focused journal, or of a "Daily Prompts" journal.
    private func drawPrompt() {
        let target: Journal
        if let journal = focusedJournal, journal.kind == .user, !journal.isPrivate {
            target = journal
        } else if let existing = journals.first(where: { $0.kind == .user && !$0.isPrivate }) {
            target = existing
        } else if model.canMakeJournal(count: countedJournals) {
            target = JournalStore.makeJournal(title: "Daily Prompts", coverID: "cover-moon", band: 0x23395B, template: model.defaultTemplate, firstPage: false, in: context)
        } else {
            showsPaywall = true
            return
        }
        let page = JournalStore.addPage(to: target, prompt: PromptConfig.prompt(), in: context)
        try? context.save()
        focused = .journal(target.id)
        canvasRequest = CanvasRequest(journal: target, pageIndex: page.index)
    }
}
