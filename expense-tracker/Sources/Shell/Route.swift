import SwiftUI

/// Every page that opens over a tab.
enum Route: Hashable {
    /// An envelope, in the period that is `offset` steps away from the open one.
    case envelope(Category, offset: Int)
    case account(Account)
}

/// The pages that are open over each tab.
struct TabPaths {
    private var pages: [AppTab: [Route]] = [:]

    subscript(tab: AppTab) -> [Route] {
        get { pages[tab] ?? [] }
        set { pages[tab] = newValue }
    }
}

extension View {
    /// The pages a tab's stack can open. Each grows out of the paper that was tapped.
    func routes(in namespace: Namespace.ID) -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .envelope(let category, let offset):
                EnvelopePage(category: category, offset: offset)
                    .navigationTransition(.zoom(sourceID: route, in: namespace))
            case .account(let account):
                AccountPage(account: account)
                    .navigationTransition(.zoom(sourceID: route, in: namespace))
            }
        }
    }
}
