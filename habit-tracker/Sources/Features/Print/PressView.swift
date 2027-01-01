import SwiftUI

/// A sheet on the press. Give it how many days of ink it should have and it does the rest: new ink is
/// rolled on by Dot, ink that is taken back lifts off, and another sheet slides in over the old one.
struct PressView: View {
    let sheet: PrintSheet
    let days: Double
    /// Changes when the same place shows something else, such as another day of the week. The ink then
    /// changes with a quick sweep, without Dot.
    var scene = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// What is dry on the sheet; the pass adds to it or takes from it.
    @State private var settled: Double
    @State private var onPress: PrintSheet
    @State private var pass: Pass?

    private struct Target: Equatable {
        let sheet: PrintSheet
        let days: Double
        let scene: Int
    }

    private struct Pass: Equatable {
        enum Kind { case roll, sweep, lift }

        let id = UUID()
        let kind: Kind
        let start = Date.now
        /// Where the ink ends when the pass is over.
        var goal: Double

        var length: TimeInterval { kind == .roll ? Motion.pass : Motion.lift }
    }

    init(sheet: PrintSheet, days: Double, scene: Int = 0) {
        self.sheet = sheet
        self.days = days
        self.scene = scene
        _settled = State(initialValue: days)
        _onPress = State(initialValue: sheet)
    }

    var body: some View {
        ZStack {
            TimelineView(.animation(paused: pass == nil)) { timeline in
                print(at: timeline.date)
            }
            .id(onPress)
            .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
        .onChange(of: Target(sheet: sheet, days: days, scene: scene)) { old, new in change(from: old, to: new) }
        .task(id: pass?.id) {
            guard let pass else { return }
            try? await Task.sleep(for: .seconds(pass.length))
            guard !Task.isCancelled, self.pass?.id == pass.id else { return }
            settled = self.pass?.goal ?? days
            self.pass = nil
        }
        .accessibilityHidden(true)
    }

    private func change(from old: Target, to new: Target) {
        if new.sheet != onPress {
            withAnimation(Motion.unlessReduced(Motion.sheet, reduceMotion)) {
                onPress = new.sheet
                settled = new.days
                pass = nil
            }
        } else if reduceMotion {
            settled = new.days
            pass = nil
        } else if new.scene != old.scene {
            start(Pass(kind: new.days < settled ? .lift : .sweep, goal: new.days))
        } else if var current = pass, current.kind == .roll, new.days > settled {
            // Tapped again while Dot is on the way: Dot simply carries more.
            current.goal = new.days
            pass = current
        } else if new.days != settled {
            start(Pass(kind: new.days < settled ? .lift : .roll, goal: new.days))
        }
    }

    private func start(_ next: Pass) {
        // A pass that is cut short leaves its ink where it was going.
        if let pass { settled = pass.goal }
        pass = next.goal == settled ? nil : next
    }

    /// The sheet at one moment of the pass, or dry when there is none.
    private func print(at now: Date) -> PrintView {
        guard let pass else { return PrintView(sheet: onPress, days: settled) }
        let done = min(1, max(0, now.timeIntervalSince(pass.start) / pass.length))
        let low = min(settled, pass.goal)
        let high = Float(max(settled, pass.goal) / Double(PrintSheet.length))
        switch pass.kind {
        case .lift:
            return PrintView(sheet: onPress, days: low, pass: InkPass(upTo: high, front: Float(1.25 - done * 1.3)))
        case .sweep:
            return PrintView(sheet: onPress, days: low, pass: InkPass(upTo: high, front: Float(done * 1.3)))
        case .roll:
            // Slow on to the paper, quick over it, slow off.
            let eased = done * done * (3 - 2 * done)
            let middle = -0.55 + eased * 2.1
            return PrintView(sheet: onPress, days: low, pass: InkPass(upTo: high, front: Float(middle - 0.22)), roller: middle)
        }
    }
}
