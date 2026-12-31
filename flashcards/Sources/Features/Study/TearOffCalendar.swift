import SwiftUI

/// A block calendar with one leaf for each day. Leaves are torn off until today is on top.
struct TearOffCalendar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Oldest first; the last one is today.
    let days: [Date]
    let torn: Int

    private static let size = CGSize(width: 176, height: 196)

    var body: some View {
        ZStack {
            // The rest of the year under today's leaf.
            ForEach(0..<3, id: \.self) { sheet in
                RoundedRectangle(cornerRadius: Theme.Radius.box)
                    .fill(sheet == 2 ? Theme.paper : Theme.paperEdge)
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.box).strokeBorder(.black.opacity(0.08)) }
                    .offset(y: CGFloat(3 - sheet) * 3)
            }
            ForEach(Array(days.enumerated()), id: \.element) { index, day in
                let isTorn = index < torn
                leaf(day)
                    .rotationEffect(.degrees(isTorn ? -34 : 0), anchor: .topLeading)
                    .offset(x: isTorn ? -70 : 0, y: isTorn ? 460 : 0)
                    .animation(reduceMotion ? nil : Motion.tear, value: torn)
                    .opacity(isTorn ? 0 : 1)
                    .animation(reduceMotion ? nil : Motion.fade.delay(0.3), value: torn)
                    .zIndex(Double(days.count - index))
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .accessibilityHidden(true)
    }

    private func leaf(_ day: Date) -> some View {
        VStack(spacing: 0) {
            Text(day, format: .dateTime.weekday(.wide))
                .font(Theme.Typeface.cover(21))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(Theme.flame)
            Spacer(minLength: 0)
            Text(day, format: .dateTime.day())
                .font(.system(size: 104, weight: .black).width(.condensed))
                .foregroundStyle(Theme.onPaper)
                .frame(height: 100)
            Text(day, format: .dateTime.month(.wide))
                .font(Theme.Typeface.cover(17))
                .foregroundStyle(Theme.onPaper.opacity(0.6))
            Spacer(minLength: 0)
        }
        .background(Theme.paper)
        .clipShape(.rect(cornerRadius: Theme.Radius.box))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.box).strokeBorder(.black.opacity(0.08)) }
    }
}
