import SwiftUI

/// Remembers where sheets stand on the screen. A sheet that changes pages starts from there.
struct SheetPlaces {
    /// The one sheet of the first run, from page to page.
    var firstRun: CGRect?
    /// The sheet of each habit, on Today or on its own page.
    var habits: [UUID: CGRect] = [:]
    /// The Wall in the tab bar, where finished prints go.
    var wall: CGRect?
}

/// Lets a view start in the frame it had on the page before, and move from there to its own place.
struct Arrival: ViewModifier {
    let origin: CGRect?
    @State private var progress = 0.0

    func body(content: Content) -> some View {
        content
            .modifier(Travel(origin: origin, progress: progress))
            .onAppear { withAnimation(Motion.sheet) { progress = 1 } }
    }
}

/// Part of the way from `origin` to the view's own place. The place is read for each picture, because a
/// new page can still move while it is laid out for the first time.
private struct Travel: ViewModifier, Animatable {
    let origin: CGRect?
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content.visualEffect { [origin, left = 1 - progress] view, proxy in
            let place = proxy.frame(in: .global)
            let start = place.width < 1 ? place : origin ?? place
            return view
                .scaleEffect(place.width < 1 ? 1 : 1 + (start.width / place.width - 1) * left)
                .offset(x: (start.midX - place.midX) * left, y: (start.midY - place.midY) * left)
        }
    }
}
