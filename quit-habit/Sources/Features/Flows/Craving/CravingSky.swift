import SwiftUI

/// The craving as weather: the stronger it is, the darker the sky and the harder the rain. On the last
/// page the sky opens with the strength of the start and clears to the strength of now.
struct CravingSky: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let strength: Int
    var from: Int?
    @State private var shown: Int?

    private var level: Double {
        let range = Double(Strength.range.upperBound - Strength.range.lowerBound)
        return Double((shown ?? from ?? strength) - Strength.range.lowerBound) / range
    }

    var body: some View {
        SkyScene(haze: 0.10 + 0.85 * level, sun: 0.5, walk: from == nil ? 0 : 0.6, storm: level)
            .frame(height: Theme.Size.cravingSky)
            .overlay(alignment: .bottom) {
                Art.duoCalm.image
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.cravingSky * 0.62)
                    .padding(.bottom, Theme.Spacing.sm)
                    .accessibilityHidden(true)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .animation(Motion.reduced(Motion.sky, reduceMotion: reduceMotion), value: shown)
            .animation(Motion.reduced(Motion.sky, reduceMotion: reduceMotion), value: strength)
            .task(id: strength) {
                if from != nil, shown == nil { try? await Task.sleep(for: .milliseconds(500)) }
                shown = strength
            }
    }
}
