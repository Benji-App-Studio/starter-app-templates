import StoreKit
import SwiftData
import SwiftUI

/// The app: five tabs in the reference's order. Where the reference has an AI assistant, this app
/// has Quill's page, built from the reader's own numbers. The library's sheets, the session timer
/// and the paywall are presented from here, so they work the same from every screen.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.requestReview) private var requestReview
    @State private var router = LibraryRouter()
    @AppStorage("library.seededShelves") private var seededShelves = false

    var body: some View {
        @Bindable var model = model
        @Bindable var router = router
        TabView(selection: $model.tab) {
            Tab("My Books", systemImage: "books.vertical", value: AppTab.books) { BooksView() }
            Tab("Goals", systemImage: "target", value: AppTab.goals) { GoalsView() }
            Tab("Stats", systemImage: "chart.bar", value: AppTab.stats) { StatsView() }
            Tab(AppConfig.mascotName, systemImage: "sparkles", value: AppTab.quill) { QuillView() }
            Tab("Store", systemImage: "leaf", value: AppTab.store) { StoreView() }
        }
        .environment(router)
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $router.sheet, onDismiss: {
            router.wrapUp = router.pendingWrapUp
            router.pendingWrapUp = nil
        }) { sheet in
            Group {
                switch sheet {
                case .addBook: BookFormSheet()
                case let .edit(book): BookFormSheet(book: book)
                case let .finish(book): FinishBookSheet(book: book)
                case let .manualSession(book): ManualSessionSheet(book: book)
                case .shelfSelect: ShelfSelectSheet()
                case .options: LibraryOptionsSheet()
                case let .endGoal(book): EndGoalSheet(book: book)
                }
            }
            .environment(router)
        }
        .fullScreenCover(item: $router.session) { book in
            SessionView(book: book)
        }
        .fullScreenCover(item: $router.wrapUp) { outcome in
            WrapUpFlow(outcome: outcome) { router.wrapUp = nil }
        }
        .sheet(item: $model.presentedPaywall) { entry in
            switch entry {
            case .plans: PlansView { model.presentedPaywall = nil }
            case .offer: OfferView { model.presentedPaywall = nil }
            }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.presentedPaywall = nil }
        }
        .task {
            // Right after the first-run flow, as the reference does: the system decides whether
            // the prompt shows, and it never shows twice from here.
            guard !model.reviewAsked else { return }
            model.reviewAsked = true
            try? await Task.sleep(for: .seconds(Motion.reviewDelay))
            if model.presentedPaywall == nil { requestReview() }
        }
        .task {
            guard !seededShelves else { return }
            seededShelves = true
            let existing = (try? context.fetch(FetchDescriptor<Shelf>())) ?? []
            for name in LibraryConfig.starterShelves where !existing.contains(where: { $0.name == name }) {
                context.insert(Shelf(name: name))
            }
        }
    }
}
