import SwiftUI

/// The outlined capsule that fills while the plan "loads", shared by the loader and the story slides.
struct LoadingBar: View {
    let progress: Double
    var tint: Color = Theme.ink

    var body: some View {
        Capsule()
            .strokeBorder(tint, lineWidth: 2)
            .background(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(tint)
                        .padding(3)
                        .frame(width: max(proxy.size.width * min(max(progress, 0), 1), 12))
                }
            }
            .frame(width: 200, height: 12)
            .accessibilityElement()
            .accessibilityLabel("Loading")
            .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
