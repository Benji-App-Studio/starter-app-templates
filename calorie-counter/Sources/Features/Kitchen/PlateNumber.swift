import SwiftUI

/// The number in the middle of the donut and the word under it.
struct PlateNumber: Equatable {
    let value: Int
    let caption: String
    /// What VoiceOver says for the whole plate.
    let spoken: String

    static func day(_ calories: Int) -> PlateNumber {
        PlateNumber(value: calories, caption: "a day", spoken: "\(calories) calories a day")
    }

    /// What is left of the day, or how much was too much.
    static func left(eaten: Int, goal: Int, burned: Int = 0) -> PlateNumber {
        let rest = goal + burned - eaten
        return rest >= 0
            ? PlateNumber(value: rest, caption: "left", spoken: "\(rest) calories left, \(eaten) eaten")
            : PlateNumber(value: -rest, caption: "over", spoken: "\(-rest) calories over your goal, \(eaten) eaten")
    }
}

/// Sized with the donut, not with Dynamic Type: it has to stay inside the hole. The same number stands in
/// words below the plate.
struct PlateNumberView: View {
    let number: PlateNumber
    let donut: CGFloat

    var body: some View {
        VStack(spacing: -donut * 0.012) {
            CountingNumber(number.value)
                .font(.system(size: donut * 0.15, weight: .black, design: .rounded).monospacedDigit())
            Text(number.caption)
                .font(.system(size: donut * 0.072, weight: .bold, design: .rounded))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(Theme.plateInk)
        .accessibilityHidden(true)
        .overlay {
            if !number.spoken.isEmpty { Color.clear.accessibilityElement().accessibilityLabel(number.spoken) }
        }
    }
}
