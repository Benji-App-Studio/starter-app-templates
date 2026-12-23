import Foundation

/// One bar of a chart: a label, where it sits in time, and a count.
struct BucketCount: Identifiable, Hashable {
    let label: String
    let date: Date
    let count: Int

    var id: Date { date }
}
