import Foundation

/// One dot of ink on a sheet, in parts of the sheet's width.
nonisolated struct InkDot: Sendable {
    let x: Float
    let y: Float
    let radius: Float
    /// When it is printed: 0 is the first day of the sheet, just under 1 is the last.
    let order: Float
}
