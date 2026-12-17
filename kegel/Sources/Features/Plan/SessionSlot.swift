import Foundation

/// Which of today's Kegel sessions the Before you start sheet opens on.
struct SessionSlot: Identifiable, Hashable {
    let slot: Int
    var id: Int { slot }
}
