import SwiftUI

/// The four BMI bands from 15 to 40 with a marker at the person's value.
struct BMIScale: View {
    let bmi: Double
    private let bands: [(upper: Double, category: BMICategory)] = [(18.5, .under), (25, .healthy), (30, .over), (40, .obese)]
    private let lower = 15.0

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                HStack(spacing: 2) {
                    ForEach(bands.indices, id: \.self) { index in
                        let start = index == 0 ? lower : bands[index - 1].upper
                        Capsule()
                            .fill(bands[index].category.color)
                            .frame(width: max(0, width * (bands[index].upper - start) / (40 - lower) - 2))
                    }
                }
                .frame(height: 8)
                Circle()
                    .fill(Theme.surface)
                    .stroke(Theme.ink, lineWidth: 3)
                    .frame(width: 16, height: 16)
                    .offset(x: width * min(1, max(0, (bmi - lower) / (40 - lower))) - 8)
            }
            .frame(height: 16)
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}
