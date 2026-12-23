import CoreGraphics

/// The collage templates. Each is a 4:5 sheet of paper with photo slots in unit space.
enum CollageLayout: String, CaseIterable, Identifiable {
    case pair, trio, grid, booth, feature

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pair: "Pair"
        case .trio: "Trio"
        case .grid: "Four up"
        case .booth: "Photo booth"
        case .feature: "Feature"
        }
    }

    var line: String {
        switch self {
        case .pair: "Two photos, side by side"
        case .trio: "One wide over two"
        case .grid: "Four squares"
        case .booth: "Three frames in a strip"
        case .feature: "One large, two small"
        }
    }

    /// Paper shape, width over height.
    static let aspect: CGFloat = 4.0 / 5.0

    var slotCount: Int { unitSlots.count }

    /// Slots in a 1×1 space before margins.
    private var unitSlots: [CGRect] {
        switch self {
        case .pair:
            [CGRect(x: 0, y: 0, width: 0.5, height: 1), CGRect(x: 0.5, y: 0, width: 0.5, height: 1)]
        case .trio:
            [CGRect(x: 0, y: 0, width: 1, height: 0.5),
             CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5), CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5)]
        case .grid:
            [CGRect(x: 0, y: 0, width: 0.5, height: 0.5), CGRect(x: 0.5, y: 0, width: 0.5, height: 0.5),
             CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5), CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5)]
        case .booth:
            [CGRect(x: 0.2, y: 0, width: 0.6, height: 1.0 / 3),
             CGRect(x: 0.2, y: 1.0 / 3, width: 0.6, height: 1.0 / 3),
             CGRect(x: 0.2, y: 2.0 / 3, width: 0.6, height: 1.0 / 3)]
        case .feature:
            [CGRect(x: 0, y: 0, width: 0.62, height: 1),
             CGRect(x: 0.62, y: 0, width: 0.38, height: 0.5), CGRect(x: 0.62, y: 0.5, width: 0.38, height: 0.5)]
        }
    }

    /// Slot rects for a sheet of this size, with paper margins, gaps and room for a caption below.
    func slots(in size: CGSize) -> [CGRect] {
        let margin = size.width * 0.06
        let gap = size.width * 0.025
        let captionRoom = size.height * 0.1
        let area = CGRect(x: margin, y: margin, width: size.width - margin * 2,
                          height: size.height - margin * 2 - captionRoom)
        return unitSlots.map { unit in
            CGRect(
                x: area.minX + unit.minX * area.width,
                y: area.minY + unit.minY * area.height,
                width: unit.width * area.width,
                height: unit.height * area.height
            )
            .insetBy(dx: gap / 2, dy: gap / 2)
        }
    }
}
