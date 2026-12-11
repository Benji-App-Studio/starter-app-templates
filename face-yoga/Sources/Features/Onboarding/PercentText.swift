import SwiftUI

/// A percentage that counts along with an animated value, so the number keeps step with its bar.
@Animatable
struct PercentText: View {
    var value: Double

    var body: some View {
        Text("\(Int((value * 100).rounded()))%")
    }
}
