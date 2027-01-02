import SwiftUI

/// The herbarium lies open and its pages turn by themselves one time: the own flower, the routines, the page for the doctor.
/// A tap turns on.
struct OpenBook: View {
    let diary: Diary
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 1.4 means that the second page is being turned.
    @State private var turned = 0.0
    private let count = 3

    var body: some View {
        ZStack {
            // The last sheet lies there from the start, the first one is on top.
            ForEach((0..<count).reversed(), id: \.self) { index in
                Turning(t: min(1, max(0, turned - Double(index))), isLast: index == count - 1) { sheet(index) }
                    .zIndex(Double(count - index))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 232)
        .contentShape(.rect)
        .onTapGesture { turn(to: turned.rounded(.down) + 1 > Double(count - 1) ? 0 : turned.rounded(.down) + 1) }
        .task {
            guard !reduceMotion else { return }
            for next in 1..<count {
                try? await Task.sleep(for: .seconds(next == 1 ? 1.8 : 2.6))
                guard !Task.isCancelled else { return }
                turn(to: Double(next))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your herbarium, with your own flower, routines with Posy and a page for your doctor")
    }

    private func turn(to new: Double) { withAnimation(reduceMotion ? nil : .timingCurve(0.45, 0, 0.2, 1, duration: 0.95)) { turned = new } }

    @ViewBuilder private func sheet(_ index: Int) -> some View {
        Group {
            switch index {
            case 0:
                HStack(spacing: Theme.Spacing.md) {
                    FlowerDrawing(petals: diary.petals(), palette: .pressed, open: 60, isPressed: true).frame(width: 176, height: 176)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your flower").font(Theme.Typeface.heading)
                        Text("Each cycle gets its own page. That is free.").font(Theme.Typeface.note)
                    }
                }
            case 1:
                VStack(spacing: Theme.Spacing.xs) {
                    HStack(spacing: 0) { ForEach([PosyPose.catcow, .legs, .reach], id: \.self) { PosyView(pose: $0).frame(maxWidth: .infinity) } }
                    Text("Ten poses, and Posy shows each one").font(Theme.Typeface.heading).multilineTextAlignment(.center)
                }
            default:
                VStack(alignment: .leading, spacing: 5) {
                    Text("For your doctor").font(Theme.Typeface.heading)
                    ForEach(CycleReport.text(diary).split(separator: "\n").dropFirst().prefix(6), id: \.self) { Text($0).font(Theme.Typeface.note).lineLimit(1) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .foregroundStyle(Theme.pencil)
        .padding(.horizontal, Theme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Paper() }
        .clipShape(.rect(cornerRadius: 20))
    }
}

/// A sheet that turns over its left edge. Past the middle it is gone behind the spine.
private struct Turning<Content: View>: View, Animatable {
    var t: Double
    let isLast: Bool
    @ViewBuilder let content: Content

    nonisolated var animatableData: Double {
        get { t }
        set { t = newValue }
    }

    var body: some View {
        content
            .overlay { Color.black.opacity(0.28 * t).clipShape(.rect(cornerRadius: 20)).allowsHitTesting(false) }
            .rotation3DEffect(.degrees(isLast ? 0 : -92 * t), axis: (0, 1, 0), anchor: .leading, perspective: 0.42)
            .opacity(t >= 1 && !isLast ? 0 : 1)
            .shadow(color: .black.opacity(isLast ? 0 : 0.10), radius: 5, x: 2, y: 2)
    }
}
