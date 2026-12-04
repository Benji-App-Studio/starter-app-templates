import SwiftUI

/// The Pro tour's progress row: five numbered steps and a check, joined by a bar that fills up to
/// the current one.
struct ProTourProgress: View {
    let current: ProTourPage

    var body: some View {
        HStack(spacing: 0) {
            ForEach(ProTourPage.allCases, id: \.self) { page in
                if page != .adFree {
                    Capsule()
                        .fill(page.rawValue <= current.rawValue ? Theme.accent : Theme.raised)
                        .frame(height: Theme.Size.progressBar)
                }
                node(page)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .animation(Motion.fill, value: current)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(min(current.rawValue + 1, ProTourPage.numberedCount)) of \(ProTourPage.numberedCount)")
    }

    private func node(_ page: ProTourPage) -> some View {
        let reached = page.rawValue <= current.rawValue
        return Group {
            if page == .trial {
                Image(systemName: "checkmark")
                    .font(Theme.Icon.cell)
            } else {
                Text("\(page.rawValue + 1)")
                    .font(Theme.Typeface.badge)
            }
        }
        .foregroundStyle(reached ? Theme.onAccent : Theme.muted)
        .frame(width: Theme.Size.proTourNode, height: Theme.Size.proTourNode)
        .background(reached ? Theme.accent : Theme.raised, in: .circle)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
