import SwiftUI

/// "All" and one chip per kind of entry the person has, each with its count. One is chosen at a time.
struct DiaryFilterBar: View {
    let kinds: [DiaryKind]
    let counts: [DiaryKind: Int]
    let total: Int
    @Binding var selection: DiaryKind?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private static let allID = "all"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    chip(title: "All", symbol: nil, count: total, kind: nil)
                        .id(Self.allID)
                    ForEach(kinds) { kind in
                        chip(title: kind.title, symbol: kind.symbol, count: counts[kind] ?? 0, kind: kind)
                            .id(kind.id)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .sensoryFeedback(.selection, trigger: selection)
            // A chip chosen at the edge of the row slides to the middle, so the active filter is
            // always in view.
            .onChange(of: selection) { _, chosen in
                withAnimation(Motion.reduced(Motion.quick, reduceMotion: reduceMotion)) {
                    proxy.scrollTo(chosen?.id ?? Self.allID, anchor: .center)
                }
            }
        }
    }

    private func chip(title: String, symbol: String?, count: Int, kind: DiaryKind?) -> some View {
        let isSelected = selection == kind
        return Button {
            selection = kind
        } label: {
            HStack(spacing: Theme.Spacing.xxs + 2) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.onAccent : (kind?.ink ?? Theme.ink))
                }
                Text(title)
                    .font(Theme.Typeface.small)
                Text("\(count)")
                    .font(Theme.Typeface.quiet)
                    .monospacedDigit()
                    .opacity(isSelected ? Theme.Fade.pressed : 1)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.secondary)
            }
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.filterChip)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
            .overlay {
                Capsule().strokeBorder(isSelected ? Color.clear : Theme.hairline, lineWidth: Theme.Stroke.hairline)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title), \(count)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
