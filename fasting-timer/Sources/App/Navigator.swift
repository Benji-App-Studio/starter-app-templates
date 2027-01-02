import Observation
import SwiftUI

/// Which page is open. The table is always there; the other three lie beside it and slide.
@Observable
final class Navigator {
    private(set) var tab = AppTab.table
    /// 1 when the new page lies to the right of the old one.
    private(set) var direction: CGFloat = 1
    var sheet: AppSheet?
    /// The plans are on the table, and why.
    private(set) var priceReason: PaywallReason?
    /// The candle is being cut to another length.
    private(set) var isCutting = false

    func go(_ new: AppTab) {
        guard new != tab else { return }
        direction = new.place > tab.place ? 1 : -1
        withAnimation(Motion.slide) {
            tab = new
            isCutting = false
        }
    }

    func cut(_ on: Bool) {
        if on { go(.table) }
        withAnimation(Motion.arrive) { isCutting = on }
    }

    func askPrice(_ reason: PaywallReason) {
        let waits = sheet != nil
        sheet = nil
        Task {
            // The sheet goes down first.
            if waits { try? await Task.sleep(for: .milliseconds(420)) }
            withAnimation(Motion.slide) { priceReason = reason }
        }
    }

    func closePrice() {
        withAnimation(Motion.slide) { priceReason = nil }
    }

    func reset() {
        tab = .table
        sheet = nil
        priceReason = nil
        isCutting = false
    }
}
