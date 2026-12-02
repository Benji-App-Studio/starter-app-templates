import SwiftUI

/// The empty state for Counter, Milestones and History: the drawn trail, one sentence, one action.
/// Centered when it fits, scrollable at large text sizes.
struct EmptyTrail: View {
    let title: String
    let message: String

    var body: some View {
        ViewThatFits(in: .vertical) {
            EmptyTrailBody(title: title, message: message)
                .frame(maxHeight: .infinity)
            ScrollView {
                EmptyTrailBody(title: title, message: message)
            }
        }
        .background(Theme.background)
    }
}
