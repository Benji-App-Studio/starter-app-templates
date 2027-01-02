import SwiftUI

/// The app after the paywall: the instrument, all patterns, and the book.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Breathe", systemImage: "wind", value: AppTab.breathe) { BreatheView() }
            Tab("Patterns", systemImage: "square.stack", value: AppTab.patterns) { PatternsView() }
            Tab("Book", systemImage: "book.closed", value: AppTab.book) { BookView() }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
    }
}
