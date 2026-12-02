import SwiftUI

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// A translucent color whose strength differs by appearance (hairlines read weaker on dark paper).
    init(light: UInt32, dark: UInt32, lightAlpha: Double, darkAlpha: Double) {
        self.init(uiColor: UIColor { @Sendable traits in
            let isDark = traits.userInterfaceStyle == .dark
            return UIColor(rgb: isDark ? dark : light).withAlphaComponent(isDark ? darkAlpha : lightAlpha)
        })
    }
}

extension UInt32 {
    /// Blends two 0xRRGGBB colors channel by channel: 0 is `self`, 1 is `other`.
    func mixed(with other: UInt32, amount: Double) -> UInt32 {
        let t = Swift.min(1, Swift.max(0, amount))
        func channel(_ shift: UInt32) -> UInt32 {
            let a = Double((self >> shift) & 0xFF)
            let b = Double((other >> shift) & 0xFF)
            return UInt32((a + (b - a) * t).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}

private extension UIColor {
    nonisolated convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
