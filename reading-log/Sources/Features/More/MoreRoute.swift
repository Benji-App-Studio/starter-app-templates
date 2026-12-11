import SwiftUI

/// The More menu and the screens under it. Both the Stats tab and the Store tab can open them.
enum MoreRoute: Hashable {
    case menu, settings, features, faq
}

extension View {
    /// Registers the More screens on a navigation stack. `open` pushes a route onto that stack.
    func moreDestinations(open: @escaping (MoreRoute) -> Void) -> some View {
        navigationDestination(for: MoreRoute.self) { route in
            switch route {
            case .menu: MoreView(open: open)
            case .settings: SettingsView()
            case .features: ProFeaturesView()
            case .faq: FAQView()
            }
        }
    }
}
