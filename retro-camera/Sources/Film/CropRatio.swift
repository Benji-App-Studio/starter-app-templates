import CoreGraphics
import Foundation

/// Centre crops. `original` keeps the photo's own shape.
nonisolated enum CropRatio: String, Codable, Sendable, CaseIterable, Identifiable {
    case original, square, fourFive, threeFour, nineSixteen, sixteenNine

    var id: String { rawValue }

    var title: String {
        switch self {
        case .original: "Original"
        case .square: "1:1"
        case .fourFive: "4:5"
        case .threeFour: "3:4"
        case .nineSixteen: "9:16"
        case .sixteenNine: "16:9"
        }
    }

    /// Width over height, or nil for the original shape.
    var aspect: CGFloat? {
        switch self {
        case .original: nil
        case .square: 1
        case .fourFive: 4.0 / 5.0
        case .threeFour: 3.0 / 4.0
        case .nineSixteen: 9.0 / 16.0
        case .sixteenNine: 16.0 / 9.0
        }
    }

    /// The largest centred rect of this shape inside `rect`.
    func crop(_ rect: CGRect) -> CGRect {
        guard let aspect else { return rect }
        if rect.width / rect.height > aspect {
            let w = rect.height * aspect
            return CGRect(x: rect.midX - w / 2, y: rect.minY, width: w, height: rect.height)
        } else {
            let h = rect.width / aspect
            return CGRect(x: rect.minX, y: rect.midY - h / 2, width: rect.width, height: h)
        }
    }
}
