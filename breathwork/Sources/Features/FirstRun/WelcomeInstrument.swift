import SwiftUI

/// The instrument on the quiet pages. On the first one it breathes by itself, slowly.
struct WelcomeInstrument: View {
    let breathes: Bool
    let paper: BellowsPaper
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOpen = false

    var body: some View {
        PaperedConcertina(level: isOpen ? 0.86 : PaperedConcertina.rest, paper: paper)
            .task(id: breathes) {
                guard breathes, !reduceMotion else {
                    withAnimation(Motion.step) { isOpen = false }
                    return
                }
                try? await Task.sleep(for: .milliseconds(600))
                while !Task.isCancelled {
                    withAnimation(.easeInOut(duration: 4)) { isOpen = true }
                    try? await Task.sleep(for: .seconds(4.3))
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeInOut(duration: 5)) { isOpen = false }
                    try? await Task.sleep(for: .seconds(5.6))
                }
            }
    }
}
