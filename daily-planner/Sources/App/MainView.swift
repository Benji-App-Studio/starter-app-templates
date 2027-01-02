import SwiftUI

/// The app: the line, the basket and the shelf, with one field above the tabs to add something.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @State private var showsSettings = false

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Line", systemImage: "point.topleft.down.to.point.bottomright.curvepath", value: AppTab.line) {
                LineView { showsSettings = true }.tint(model.tint)
            }
            Tab("Basket", systemImage: "basket", value: AppTab.basket) { BasketView().tint(model.tint) }
            Tab("Folded", systemImage: "square.stack.3d.up", value: AppTab.folded) { FoldedView().tint(model.tint) }
        }
        // The glass of the tab bar lies over the morning and the night; ink reads on both.
        .tint(Theme.ink)
        .modifier(QuickAddBar(isShown: model.opened == nil))
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.editor) { target in EditorView(target: target, model: model).tint(model.tint) }
        .sheet(isPresented: $showsSettings) { SettingsView().tint(model.tint) }
    }
}

/// Puts the field above the tabs. On the page of one thing it goes away; iOS 26.0 cannot do that yet.
private struct QuickAddBar: ViewModifier {
    let isShown: Bool

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: isShown) { QuickAdd() }
        } else {
            content.tabViewBottomAccessory { QuickAdd() }
        }
    }
}
