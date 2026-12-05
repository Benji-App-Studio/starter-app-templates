import Foundation

/// Draft-side twins of `EntrySummary` helpers, for forms that show totals before saving.
enum EntrySummaryDraft {
    static func pumpTotal(_ draft: LogDraft) -> Double? {
        if draft.subtype == "total" { return draft.amountML }
        let sum = (draft.leftML ?? 0) + (draft.rightML ?? 0)
        return sum > 0 ? sum : nil
    }
}
