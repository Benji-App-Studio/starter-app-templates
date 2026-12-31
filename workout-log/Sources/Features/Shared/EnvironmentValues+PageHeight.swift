import SwiftUI

extension EnvironmentValues {
    /// The height a `FilledPage` has for its content. Art takes its size from it, so a small phone gets
    /// a smaller Kip and not a cut-off card.
    @Entry var pageHeight = CGFloat.infinity
}
