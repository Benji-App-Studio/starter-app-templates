import UIKit

/// How light an icon is at each point, cut to the drawn part, so every icon sits in the middle of its
/// sheet whatever empty room its file has.
nonisolated struct IconPixels: Sendable {
    private static let side = 160
    /// One byte per point: 0 is empty, else 1 + the light in 254 steps.
    private let cells: [UInt8]

    init(_ image: UIImage) {
        let side = Self.side
        let cut = PixelBuffer.cut(image, side: side)
        var cells = [UInt8](repeating: 0, count: side * side)
        for index in 0..<(side * side) where cut[index * 4 + 3] > 120 {
            cells[index] = 1 + UInt8(min(PixelBuffer.light(cut, index) * 254, 254))
        }
        self.cells = cells
    }

    /// The light at `u`, `v` (0 to 1 over the drawn part), 0 black to 1 white, or nil where it is empty.
    func light(_ u: Double, _ v: Double) -> Double? {
        guard u >= 0, u < 1, v >= 0, v < 1 else { return nil }
        let cell = cells[Int(v * Double(Self.side)) * Self.side + Int(u * Double(Self.side))]
        return cell == 0 ? nil : Double(cell - 1) / 254
    }
}
