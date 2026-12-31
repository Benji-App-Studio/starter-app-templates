import Foundation

/// What was filled in when a baby on the way arrived. It is saved once the sheet has gone, so the egg
/// hatches where the family can see it.
struct Birth {
    let baby: Baby
    let name: String
    let date: Date
}
