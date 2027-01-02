import SwiftUI

/// A cloth with its stretch of rope. Something new drops onto the rope: two pegs snap, the rope gives
/// way and comes back, and the birds that sat here fly off.
struct ClothRow: View {
    let task: PlannerTask
    let day: Date
    let clash: String?
    let aside: String?
    let side: RopeSide
    let load: CGFloat
    let now: Double?
    let travel: CGFloat
    let wind: Int
    let order: Int
    let arrives: Bool
    let onLanded: () -> Void
    let onOpen: () -> Void
    let onToggle: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 in the air, 1 on the rope.
    @State private var landed: CGFloat
    @State private var weight: CGFloat
    @State private var pegged: Bool
    @State private var birdsLeave = false

    init(task: PlannerTask, day: Date, clash: String?, aside: String?, side: RopeSide, load: CGFloat, now: Double?,
         travel: CGFloat, wind: Int, order: Int, arrives: Bool, onLanded: @escaping () -> Void,
         onOpen: @escaping () -> Void, onToggle: @escaping () -> Void) {
        self.task = task
        self.day = day
        self.clash = clash
        self.aside = aside
        self.side = side
        self.load = load
        self.now = now
        self.travel = travel
        self.wind = wind
        self.order = order
        self.arrives = arrives
        self.onLanded = onLanded
        self.onOpen = onOpen
        self.onToggle = onToggle
        _landed = State(initialValue: arrives ? 0 : 1)
        _weight = State(initialValue: arrives ? 0 : 1)
        _pegged = State(initialValue: !arrives)
    }

    var body: some View {
        let done = task.isDone(on: day)
        let heavy = (5 + CGFloat(min(task.duration, 240)) / 18) * load
        let sag = (done ? 3 : heavy) * weight
        LineStretch(side: side, sag: sag, now: now, travel: travel) {
            HangingCloth(task: task, day: day, clash: clash, aside: aside, sag: sag, wind: wind, order: order,
                         pegged: pegged, onOpen: onOpen, onToggle: onToggle)
                .rotationEffect(.degrees(reduceMotion ? 0 : (1 - landed) * -9), anchor: .top)
                .offset(y: reduceMotion ? 0 : (1 - landed) * -340)
                .opacity(reduceMotion ? landed : min(landed * 6, 1))
        }
        .overlay(alignment: .top) { if birdsLeave { BirdsLeaving() } }
        .animation(reduceMotion ? Motion.still : Motion.fold, value: done)
        .zIndex(landed < 1 ? 1 : 0)
        .task(id: arrives) { if arrives { await land() } }
    }

    private func land() async {
        // Wait until the sheet it came from has gone.
        try? await Task.sleep(for: .milliseconds(reduceMotion ? 150 : 480))
        if reduceMotion {
            withAnimation(Motion.still) { landed = 1; weight = 1; pegged = true }
        } else {
            birdsLeave = true
            withAnimation(Motion.drop) { landed = 1 }
            try? await Task.sleep(for: .milliseconds(330))
            pegged = true
            withAnimation(Motion.rope) { weight = 1 }
            try? await Task.sleep(for: .milliseconds(900))
            birdsLeave = false
        }
        landed = 1
        weight = 1
        pegged = true
        onLanded()
    }
}

/// Three birds that take off when something lands beside them.
private struct BirdsLeaving: View {
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSince(start)
            ZStack {
                ForEach(0..<3, id: \.self) { index in
                    let delay = Double(index) * 0.07
                    let part = max(0, time - delay)
                    let way: Double = index == 1 ? -1 : 1
                    Bird(looksLeading: way < 0, flap: sin(part * 34))
                        .frame(width: 24, height: 22)
                        .offset(x: CGFloat(index - 1) * 34 + way * part * part * 190, y: -6 - part * 210 - part * part * 60)
                        .opacity(part > 0.9 ? 0 : 1)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
