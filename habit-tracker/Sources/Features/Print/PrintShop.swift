import UIKit

/// Keeps what is slow to work out: the pixels of each icon, the dots of each picture and the small
/// two-ink icons.
@MainActor
enum PrintShop {
    private struct TableKey: Hashable {
        let icon: String
        let layout: PrintLayout
    }

    private struct StampKey: Hashable {
        let icon: String
        let ink: HabitColor
        let isDark: Bool
    }

    private static var pixels: [String: IconPixels] = [:]
    private static var tables: [TableKey: DotTable] = [:]
    private static var stamps: [StampKey: UIImage] = [:]

    static func table(for sheet: PrintSheet) -> DotTable {
        let key = TableKey(icon: sheet.icon, layout: sheet.layout)
        if let table = tables[key] { return table }
        let table = DotTable(icon: pixels(for: sheet.icon), layout: sheet.layout)
        tables[key] = table
        return table
    }

    /// An icon in one ink and an outline, for places too small for dots.
    static func stamp(_ icon: String, ink: HabitColor, isDark: Bool) -> UIImage {
        let key = StampKey(icon: icon, ink: ink, isDark: isDark)
        if let stamp = stamps[key] { return stamp }
        let stamp = InkStamp.make(from: UIImage(named: icon) ?? UIImage(), ink: ink.hex, isDark: isDark)
        stamps[key] = stamp
        return stamp
    }

    private static func pixels(for icon: String) -> IconPixels {
        if let known = pixels[icon] { return known }
        let found = IconPixels(UIImage(named: icon) ?? UIImage())
        pixels[icon] = found
        return found
    }
}
