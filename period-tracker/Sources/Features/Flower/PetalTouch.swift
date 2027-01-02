import SwiftData
import SwiftUI
import UIKit

/// Fingers on the flower. Slide round it or tap a petal: that day is held up. Hold the heart: a new period starts.
struct PetalTouch: View {
    let diary: Diary
    let layout: SillLayout
    @Environment(FlowerStage.self) private var stage
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var hold = 0.0
    @State private var started = false

    private var canStart: Bool { diary.canStartPeriod && !stage.isTurning }
    private var canChoose: Bool { diary.book.current != nil && !stage.isTurning }
    private var box: CGFloat { layout.radius * 2.16 }

    var body: some View {
        ZStack {
            Color.clear
                .contentShape(.circle)
                .gesture(RoundPan(isHeld: stage.chosen != nil) { point in choose(at: point) })
                .onTapGesture(coordinateSpace: .local) { point in
                    let index = index(at: point)
                    if canChoose { stage.choose(index == stage.chosen ? nil : index) }
                }
            heart
        }
        .frame(width: box, height: box)
        .position(layout.center)
        .frame(width: layout.size.width, height: layout.size.height)
        .sensoryFeedback(.selection, trigger: stage.chosen)
        .sensoryFeedback(.success, trigger: started)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Flower of this cycle")
        .accessibilityValue(spoken)
        .accessibilityAdjustableAction { direction in
            guard canChoose else { return }
            let now = stage.chosen ?? max(0, min(stage.petals.count, Int(diary.open)) - 1)
            stage.choose(min(stage.petals.count - 1, max(0, now + (direction == .increment ? 1 : -1))))
        }
    }

    private var spoken: String {
        guard let chosen = stage.chosen, let day = FlowerDay(chosen, in: diary) else { return "\(Int(diary.open)) of \(stage.petals.count) petals are open" }
        let words = day.words(diary)
        return "\(words.title). \(words.text)"
    }

    private var heart: some View {
        let size = max(Theme.Size.hit, layout.radius * 0.46)
        return Circle()
            .trim(from: 0, to: hold)
            .stroke(Theme.rose, style: StrokeStyle(lineWidth: 5, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .frame(width: size, height: size)
            .background { Circle().fill(Theme.rose.opacity(0.35 * hold)) }
            .contentShape(.circle)
            .onLongPressGesture(minimumDuration: 0.85, maximumDistance: 30) {
                hold = 0
                guard canStart else { return }
                started.toggle()
                PeriodKeeper.start(on: diary.today, diary, model: model, in: context)
            } onPressingChanged: { isDown in
                withAnimation(isDown && canStart ? .linear(duration: 0.8) : .smooth(duration: 0.25)) { hold = isDown && canStart ? 1 : 0 }
            }
    }

    private func index(at point: CGPoint) -> Int {
        let angle = atan2(point.x - box / 2, box / 2 - point.y), count = stage.petals.count
        return (Int((angle / (2 * .pi) * Double(count)).rounded()) + count) % count
    }

    private func choose(at point: CGPoint) {
        guard canChoose else { return }
        stage.choose(index(at: point))
    }
}

/// A finger that moves round. It begins when it goes sideways, so the page still scrolls up and down; once a petal is held up,
/// it follows in every direction.
private struct RoundPan: UIGestureRecognizerRepresentable {
    let isHeld: Bool
    let onMove: (CGPoint) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        pan.maximumNumberOfTouches = 1
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) { context.coordinator.isHeld = isHeld }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        if pan.state == .began || pan.state == .changed { onMove(context.converter.localLocation) }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isHeld = false

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard !isHeld, let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            return abs(speed.x) > abs(speed.y)
        }
    }
}
