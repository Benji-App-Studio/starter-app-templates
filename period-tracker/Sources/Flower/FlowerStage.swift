import Observation
import SwiftUI

/// The one flower that stands on the sill, from the first page to the last. Pages tell it what to show; it knows how to get
/// there.
@Observable
final class FlowerStage {
    private(set) var petals: [Petal] = Array(repeating: Petal(), count: 28)
    private(set) var open = 0.0
    /// 0 is a seed in the earth, 1 the full plant.
    private(set) var growth = 1.0
    /// The size of the head: 0 none, 1 full.
    private(set) var bud = 1.0
    private(set) var fall = 0.0
    /// The petal that is held up.
    private(set) var chosen: Int?
    private(set) var chosenPlace = 0.0
    private(set) var lift = 0.0
    /// The old flower lets go and a new one comes. Nothing else may change it meanwhile.
    private(set) var isTurning = false
    var isStill = false
    private var next: (petals: [Petal], open: Double)?

    // MARK: First start

    /// Nothing but a seed in the pot.
    func sow(_ new: [Petal]) {
        choose(nil)
        petals = new
        open = 0
        growth = 0
        bud = 0
    }

    func grow(to new: Double, head: Double = 0) {
        withAnimation(isStill ? nil : Motion.grow) {
            growth = new
            bud = head
        }
    }

    // MARK: Days

    /// Shows the cycle as it is.
    func show(_ new: [Petal], open count: Double, isAnimated: Bool = true) {
        guard !isTurning else { next = (new, count); return }
        // Other petals in number: they can't move into each other, so the head is drawn anew.
        if new.count != petals.count || !isAnimated || isStill {
            petals = new
            open = count
        } else {
            petals = new
            withAnimation(Motion.unfold) { open = count }
        }
        if let chosen, chosen >= new.count { choose(nil) }
    }

    /// The flower as it was when it was seen last; then the petals since then unfold one after another.
    func unfold(_ new: [Petal], from old: Double, to count: Double) {
        guard !isStill, !isTurning, old < count else { return show(new, open: count, isAnimated: false) }
        petals = new
        open = old
        withAnimation(.timingCurve(0.3, 0, 0.15, 1, duration: min(3, 1.4 + (count - old) * 0.12)).delay(0.55)) { open = count }
    }

    /// Every petal lets go and falls, and a new bud stands on the stem.
    func renew(_ new: [Petal], open count: Double) async {
        guard !isTurning else { next = (new, count); return }
        choose(nil)
        guard !isStill, open > 0 else { return show(new, open: count, isAnimated: false) }
        isTurning = true
        withAnimation(Motion.fall) { fall = 1 }
        try? await Task.sleep(for: .seconds(2.2))
        // The heart draws back, and comes again as a bud.
        withAnimation(.easeIn(duration: 0.4)) { bud = 0 }
        try? await Task.sleep(for: .seconds(0.42))
        let after = next ?? (new, count)
        next = nil
        petals = after.petals
        open = 0
        fall = 0
        withAnimation(Motion.grow) { bud = 1 }
        try? await Task.sleep(for: .seconds(0.75))
        withAnimation(Motion.unfold) { open = after.open }
        try? await Task.sleep(for: .seconds(0.9))
        isTurning = false
        if let next { self.next = nil; show(next.petals, open: next.open) }
    }

    // MARK: Choosing a day

    func choose(_ index: Int?) {
        guard index != chosen, !isTurning || index == nil else { return }
        let old = chosen
        chosen = index
        guard let index else { return withAnimation(Motion.quick) { lift = 0 } }
        // Over the top, or from nothing, it does not run round the whole flower.
        if old == nil || abs(Double(index) - chosenPlace) > Double(petals.count) / 2 {
            chosenPlace = Double(index)
            withAnimation(Motion.quick) { lift = 1 }
        } else {
            withAnimation(Motion.press) { chosenPlace = Double(index); lift = 1 }
        }
    }
}
