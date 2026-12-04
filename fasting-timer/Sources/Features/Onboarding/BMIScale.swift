import SwiftUI

/// A four-band BMI bar with a marker at the person's value.
struct BMIScale: View {
    let bmi: Double

    private let bands: [(Double, Color)] = [(18.5, Theme.water), (25, Theme.success), (30, Theme.apricot), (40, Theme.danger)]

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let position = min(max((bmi - 15) / 25, 0), 1) * width
            ZStack(alignment: .leading) {
                HStack(spacing: 2) {
                    ForEach(bands.indices, id: \.self) { index in
                        Capsule().fill(bands[index].1)
                    }
                }
                .frame(height: Theme.Size.progressBar)
                Circle()
                    .fill(Theme.surface)
                    .stroke(Theme.ink, lineWidth: Theme.Stroke.selected)
                    .frame(width: 14, height: 14)
                    .offset(x: position - 7)
            }
            .frame(height: 14)
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}
