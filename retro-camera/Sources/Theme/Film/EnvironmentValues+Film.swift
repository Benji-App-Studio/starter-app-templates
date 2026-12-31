import SwiftUI

extension EnvironmentValues {
    /// Which way the film is wound: true for the next page, false for the one before.
    @Entry var windsForward = true
    /// True while the change on screen is a page turn, so words inside the page do not change by themselves.
    @Entry var turnsPage = false
    /// The room a tab's page leaves free at its foot, for the tab bar that floats over it.
    @Entry var tabBarRoom: CGFloat = 0
}
