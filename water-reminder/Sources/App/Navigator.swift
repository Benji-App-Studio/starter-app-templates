import Observation
import SwiftUI

/// Which page is open. Between Today and the others the water rises over the screen, the pages change under it, and
/// it runs down again. The other three lie side by side and slide.
@Observable
final class Navigator {
    /// The place that is marked in the bar.
    private(set) var tab = Tab.today
    /// The page that is really on screen; it changes under water.
    private(set) var page = Tab.today
    /// 1 when the new page lies to the right of the old one.
    private(set) var direction: CGFloat = 1
    var sheet: AppSheet?
    /// The plans are on screen, and why.
    private(set) var priceReason: PaywallReason?
    @ObservationIgnored private var turn: Task<Void, Never>?

    /// Opens a page. `arrived` runs when it is there.
    func go(_ new: Tab, water: WaterBody, arrived: (() -> Void)? = nil) {
        guard new != tab else { arrived?(); return }
        let old = tab
        direction = new.place > old.place ? 1 : -1
        tab = new
        turn?.cancel()
        guard water.isMoving, new == .today || old == .today || page == .today else {
            withAnimation(water.isMoving ? Motion.arrive : Motion.quick) { page = new }
            arrived?()
            return
        }
        turn = Task {
            await water.flood()
            guard !Task.isCancelled else { return }
            withAnimation(Motion.quick) { page = new }
            arrived?()
        }
    }

    /// The sheet goes down, the water comes up, and the plans are there.
    func askPrice(_ reason: PaywallReason, water: WaterBody) {
        sheet = nil
        turn?.cancel()
        turn = Task {
            await water.flood()
            guard !Task.isCancelled else { return }
            withAnimation(Motion.quick) { priceReason = reason }
        }
    }

    func closePrice(water: WaterBody) {
        turn?.cancel()
        turn = Task {
            await water.flood()
            guard !Task.isCancelled else { return }
            withAnimation(Motion.quick) { priceReason = nil }
        }
    }

    func reset() {
        turn?.cancel()
        tab = .today
        page = .today
        sheet = nil
        priceReason = nil
    }
}
