import SwiftUI

/// A banknote cut into strips, one for each category and as wide as its share. The cuts open when the
/// page comes up. A strip that was picked in the list is pulled out a little.
struct CutNote: View {
    let rows: [CategoryTotal]
    let picked: UUID?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cut = 0.0

    /// Very small shares lie together in one last strip, or nobody could see them.
    private var strips: [Strip] {
        let total = rows.reduce(0) { $0 + $1.amount }
        guard total > 0 else { return [] }
        var result: [Strip] = []
        var start = 0.0
        for row in rows {
            let share = row.amount / total
            if share < 0.03, let last = result.last, last.isRest {
                result[result.count - 1].width += share
                result[result.count - 1].ids.append(row.id)
            } else {
                let isRest = share < 0.03
                result.append(Strip(ids: [row.id], start: start, width: share, color: isRest ? Theme.secondary : Theme.color(row.colorIndex), symbol: row.symbol, isRest: isRest))
            }
            start += share
        }
        return result
    }

    struct Strip: Identifiable {
        var ids: [UUID]
        let start: Double
        var width: Double
        let color: Color
        let symbol: String
        let isRest: Bool
        var id: UUID { ids[0] }
    }

    var body: some View {
        GeometryReader { proxy in
            let strips = strips
            let gap = 5.0
            let width = proxy.size.width
            let paper = width - gap * Double(max(strips.count - 1, 0))
            if strips.isEmpty {
                Banknote().opacity(0.45).frame(width: width, height: proxy.size.height)
            }
            ForEach(Array(strips.enumerated()), id: \.element.id) { index, strip in
                let isPicked = picked.map(strip.ids.contains) ?? false
                let open = strip.start * paper + Double(index) * gap
                let shut = strip.start * width
                piece(strip, size: proxy.size, paper: paper)
                    .rotationEffect(.degrees((index.isMultiple(of: 2) ? -0.7 : 0.8) * cut), anchor: .bottom)
                    .offset(x: shut + (open - shut) * cut, y: (index.isMultiple(of: 2) ? 2 : -2) * cut - (isPicked ? 16 : 0))
                    .opacity(picked == nil || isPicked ? 1 : 0.45)
            }
        }
        .aspectRatio(2.05, contentMode: .fit)
        .padding(.top, Theme.Spacing.xs)
        .onAppear {
            guard !reduceMotion else { cut = 1; return }
            withAnimation(.spring(duration: 0.8, bounce: 0.2).delay(0.15)) { cut = 1 }
        }
        .accessibilityHidden(true)
    }

    /// The part of one large note that lies between two cuts, washed in the colour of its category.
    private func piece(_ strip: Strip, size: CGSize, paper: Double) -> some View {
        let width = strip.width * (size.width + (paper - size.width) * cut)
        return Color.clear
            .frame(width: max(width, 1), height: size.height)
            .overlay(alignment: .leading) {
                Banknote()
                    .frame(width: size.width, height: size.height)
                    .overlay { strip.color.opacity(0.42 * cut).blendMode(.multiply) }
                    .overlay { strip.color.opacity(0.2 * cut) }
                    .offset(x: -strip.start * size.width)
            }
            .overlay(alignment: .bottomLeading) {
                if width > 48, !strip.isRest {
                    Image(systemName: strip.symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.onDisc)
                        .frame(width: 32, height: 32)
                        .background(strip.color, in: .circle)
                        .padding(8)
                        .opacity(cut)
                }
            }
            .compositingGroup()
            .clipShape(.rect(cornerRadius: 3))
            .shadow(color: Theme.shadow.opacity(0.7), radius: 3, y: 2)
    }
}
