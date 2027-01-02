import SwiftUI

extension View {
    /// Lets a tab open a thing: its cloth grows into the page.
    func thingPage(tab: AppTab, namespace: Namespace.ID) -> some View {
        modifier(ThingPage(tab: tab, namespace: namespace))
    }
}

private struct ThingPage: ViewModifier {
    let tab: AppTab
    let namespace: Namespace.ID
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        let route = Binding<ThingRoute?>(
            get: { model.opened?.tab == tab ? model.opened : nil },
            set: { if $0 != nil || model.opened?.tab == tab { model.opened = $0 } }
        )
        content.navigationDestination(item: route) { route in
            ThingView(task: route.task, day: route.day)
                .navigationTransition(.zoom(sourceID: route.task.id, in: namespace))
        }
    }
}
