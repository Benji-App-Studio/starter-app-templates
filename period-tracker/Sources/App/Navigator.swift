import Observation
import SwiftUI

/// Which page is open, what lies over it, and why the plans opened.
@Observable
final class Navigator {
    private(set) var tab = AppTab.flower
    /// 1 when the new page lies to the right of the old one.
    private(set) var direction: CGFloat = 1
    var sheet: AppSheet?
    var routine: Routine?
    private(set) var priceReason: PaywallReason?

    func go(_ new: AppTab) {
        guard new != tab else { return }
        direction = new.place > tab.place ? 1 : -1
        withAnimation(Motion.slide) { tab = new }
    }

    /// Opens something after the sheet that is open has gone down.
    func afterSheet(_ open: @escaping (Navigator) -> Void) {
        guard sheet != nil else { return open(self) }
        sheet = nil
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            open(self)
        }
    }

    func askPrice(_ reason: PaywallReason) { afterSheet { navigator in withAnimation(Motion.slide) { navigator.priceReason = reason } } }
    func closePrice() { withAnimation(Motion.slide) { priceReason = nil } }

    func play(_ routine: Routine, isPro: Bool) {
        if routine.isFree || isPro { afterSheet { $0.routine = routine } } else { askPrice(.routine) }
    }

    func reset() {
        tab = .flower
        sheet = nil
        routine = nil
        priceReason = nil
    }
}
