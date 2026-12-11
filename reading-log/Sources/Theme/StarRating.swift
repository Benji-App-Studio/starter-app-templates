import SwiftUI

/// Five stars with half steps. Read-only when `onChange` is nil; otherwise tapping a star sets
/// it, and tapping the same star again turns it into a half.
struct StarRating: View {
    let rating: Double
    var size: Font = .title3
    var onChange: ((Double) -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(1...5, id: \.self) { index in
                if let onChange {
                    Button {
                        onChange(next(for: index))
                    } label: {
                        star(index)
                            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("\(index) star\(index == 1 ? "" : "s")")
                } else {
                    star(index)
                }
            }
        }
        .accessibilityElement(children: onChange == nil ? .ignore : .contain)
        .accessibilityLabel("Rating")
        .accessibilityValue(rating == 0 ? "Not rated" : "\(rating.formatted()) of 5 stars")
    }

    private func star(_ index: Int) -> some View {
        Image(systemName: symbol(for: index))
            .font(size)
            .foregroundStyle(rating >= Double(index) - 0.5 ? Theme.star : Theme.track)
            .contentTransition(.symbolEffect(.replace))
    }

    private func symbol(for index: Int) -> String {
        if rating >= Double(index) { return "star.fill" }
        if rating >= Double(index) - 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }

    private func next(for index: Int) -> Double {
        rating == Double(index) ? Double(index) - 0.5 : Double(index)
    }
}
