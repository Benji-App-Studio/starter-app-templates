import CoreGraphics

/// Every page is the same size in points, 3:4 like the covers. Ink is stored in this space.
nonisolated enum PageGeometry {
    static let size = CGSize(width: 768, height: 1024)
    static let bounds = CGRect(origin: .zero, size: size)
    /// Distance between grid lines, dots and ruled lines.
    static let ruling: CGFloat = 32
}
