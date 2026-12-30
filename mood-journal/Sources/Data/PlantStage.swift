import Foundation

/// How far Pip's plant has grown. It is worked out from the days with something done, so it needs
/// no store of its own, and a missed day never shrinks it.
struct PlantStage: Equatable {
    let index: Int
    let activeDays: Int

    init(activeDays: Int) {
        self.activeDays = activeDays
        index = GrowthConfig.stages.lastIndex { activeDays >= $0.days } ?? 0
    }

    /// From this stage on the plant fills the whole height of its picture.
    static let firstTall = 3

    static func image(_ index: Int) -> String { "plant\(index)" }

    var title: String { GrowthConfig.stages[index].title }
    var line: String { GrowthConfig.stages[index].line }

    /// Days still needed for the next stage; nil in full bloom.
    var daysToNext: Int? {
        guard index + 1 < GrowthConfig.stages.count else { return nil }
        return GrowthConfig.stages[index + 1].days - activeDays
    }

    /// The way from this stage to the next, 0...1.
    var progress: Double {
        guard index + 1 < GrowthConfig.stages.count else { return 1 }
        let from = GrowthConfig.stages[index].days
        return Double(activeDays - from) / Double(GrowthConfig.stages[index + 1].days - from)
    }
}
