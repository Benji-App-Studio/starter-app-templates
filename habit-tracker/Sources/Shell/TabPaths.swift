import Foundation

/// The pages that are open over each tab.
struct TabPaths {
    private var pages: [AppTab: [Route]] = [:]

    subscript(tab: AppTab) -> [Route] {
        get { pages[tab] ?? [] }
        set { pages[tab] = newValue }
    }
}
