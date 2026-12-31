import SwiftUI

extension EnvironmentValues {
    /// The room the floating tab bar takes at the bottom of a tab's page.
    @Entry var tabBarRoom: CGFloat = 0
    /// The size of the page, for boxes and pictures that take their size from it.
    @Entry var pageSize = CGSize(width: 393, height: 760)
}
