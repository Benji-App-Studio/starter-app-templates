import SwiftUI

/// A percentage that counts up frame by frame as its value animates, so the loader never jumps.
struct PercentText: View, Animatable {
    var value: Double

    nonisolated var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text("\(Int((value * 100).rounded()))%")
    }
}
