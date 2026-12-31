import SwiftUI

/// One change of film: the new picture slides over the one before. Give each change its own identity.
struct FilmChange<Before: View, After: View>: View {
    /// Nil for the first picture, which is simply there.
    let before: Before?
    let after: After

    @State private var progress = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        FilterSlide(progress: before == nil ? 1 : progress) {
            before
        } after: {
            after
        }
        .transition(.identity)
        .onAppear {
            withAnimation(Motion.reduced(Motion.filterQuick, reduceMotion: reduceMotion)) { progress = 1 }
        }
    }
}
