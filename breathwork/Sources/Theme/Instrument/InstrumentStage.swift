import SwiftUI

/// There is one instrument in the app. When the page changes, it flies from its old place to its new
/// one. Each page says where its instrument stands; the root view draws the flight.
@Observable
final class InstrumentStage {
    enum Spot: Hashable { case firstRun, paywall, breathe, player }

    struct Flight: Equatable {
        var frame: CGRect
        var level: Double
        var paper: BellowsPaper
    }

    var flight: Flight?
    /// True while one page makes place for another.
    var isMoving = false
    @ObservationIgnored var frames: [Spot: CGRect] = [:]
    /// The look of the instrument when it was last seen standing.
    @ObservationIgnored var level = PaperedConcertina.rest
    @ObservationIgnored var paper = BellowsPaper.waves
}

extension View {
    /// Marks the place of the instrument on a page. It is not drawn here while it flies.
    func instrumentSpot(_ spot: InstrumentStage.Spot) -> some View {
        modifier(InstrumentSpot(spot: spot))
    }
}

private struct InstrumentSpot: ViewModifier {
    let spot: InstrumentStage.Spot
    @Environment(InstrumentStage.self) private var stage

    func body(content: Content) -> some View {
        content
            .opacity(stage.flight == nil ? 1 : 0)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { stage.frames[spot] = $0 }
    }
}
