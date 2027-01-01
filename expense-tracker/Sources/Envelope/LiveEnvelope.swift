import SwiftUI

/// The entry that was just saved. The page that shows its envelope lets a note fly out of it.
struct NoteFlight: Equatable {
    let id = UUID()
    let categoryID: UUID
}

/// An envelope that follows its money. When the level changes the notes rise or sink; when it runs
/// empty the flap shuts. After an entry was saved it waits for the editor to close, and then a note
/// leaves it.
struct LiveEnvelope: View {
    let envelope: Envelope
    /// Notes come up in a wave when a page opens; each envelope knows its place in it.
    var place = 0

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var level = 0.0
    @State private var flap = 1.0
    @State private var lifted = 0.0
    @State private var before = 0.0
    @State private var isOut = false

    var body: some View {
        EnvelopeView(tint: Theme.color(envelope.category.colorIndex), level: level, flap: flap) {
            LeavingNote(way: lifted, level: before)
        }
            .onAppear {
                guard !isOut else { return }
                isOut = true
                follow(after: reduceMotion ? 0 : 0.12 + Double(place) * Motion.wave)
            }
            .onChange(of: target) { _, _ in
                guard let flight = model.flight, flight.categoryID == envelope.id else { return follow(after: 0) }
                Task {
                    try? await Task.sleep(for: Motion.editorCloses)
                    fly()
                }
            }
    }

    private var target: [Double] { [envelope.level, envelope.isEmpty ? -1 : 1] }

    private func follow(after delay: Double) {
        guard !reduceMotion else {
            level = envelope.level
            flap = envelope.isEmpty ? -1 : 1
            return
        }
        // A flap opens before notes come up, and shuts after they are gone.
        let shuts = envelope.isEmpty
        withAnimation(Motion.notes.delay(delay + (flap < 0 ? 0.2 : 0))) { level = envelope.level }
        withAnimation(Motion.flap.delay(delay + (shuts ? 0.25 : 0))) { flap = shuts ? -1 : 1 }
    }

    private func fly() {
        guard !reduceMotion else { return follow(after: 0) }
        before = level
        withAnimation(.timingCurve(0.35, 0.1, 0.7, 0.8, duration: Motion.flight)) { lifted = 1 } completion: { lifted = 0 }
        follow(after: 0.25)
    }
}
