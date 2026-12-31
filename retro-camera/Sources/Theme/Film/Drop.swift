import SwiftUI

/// A deleted print slips off the sheet. The caller removes it once the drop has ended, so the
/// other prints close up behind it and do not fall too. With Reduce Motion it fades where it is.
struct Drop: ViewModifier {
    let isDropped: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isDropped && !reduceMotion ? 7 : 0), anchor: .topLeading)
            .offset(y: isDropped && !reduceMotion ? 90 : 0)
            .opacity(isDropped ? 0 : 1)
    }
}
