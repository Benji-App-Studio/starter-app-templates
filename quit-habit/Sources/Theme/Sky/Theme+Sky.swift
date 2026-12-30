import SwiftUI

extension Theme {
    /// The drawn sky: day in light mode, a calm night in dark mode.
    enum Sky {
        static let top = Color(light: 0xBEE1FA, dark: 0x141C4A)
        static let bottom = Color(light: 0xF2F6FC, dark: 0x0D1226)
        /// The band of light over the hills while the sun is low.
        static let dawn = Color(light: 0xFFD9B8, dark: 0x3B2F6B)
        static let sun = Color(light: 0xFFD35A, dark: 0xF4F0D8)
        static let sunLine = Color(light: 0xF0B434, dark: 0xD9D3B0)
        static let star = Color(light: 0xFFFFFF, dark: 0xFFF6D0)
        static let cloud = Color(light: 0xFFFFFF, dark: 0x33407F)
        static let cloudShade = Color(light: 0xDCEBFA, dark: 0x27326A)
        static let cloudLine = Color(light: 0x9FC3E6, dark: 0x4A599E)
        /// What clouds and air turn to when a craving is strong.
        static let storm = Color(light: 0x8C9BB8, dark: 0x1A2148)
        static let rain = Color(light: 0x6F8FC4, dark: 0x8FA6E8)
        static let hillBack = Color(light: 0xCDEEDC, dark: 0x1C2C5C)
        static let hillMiddle = Color(light: 0xB2E3C1, dark: 0x1D3A5E)
        static let hillFront = Color(light: 0x98D6A6, dark: 0x1E4757)
        static let hillLine = Color(light: 0x7DBB96, dark: 0x3A6A83)
        static let treeWarm = Color(light: 0xF6B08C, dark: 0x6B4E7C)
        static let treeCool = Color(light: 0x8ADBC6, dark: 0x2F6B80)
        /// The cloud bank that covers the screen while the whole app changes.
        static let bankBack = Color(light: 0xCFE5FA, dark: 0x2A3675)
        static let bankMiddle = Color(light: 0xE4F1FD, dark: 0x222D66)
        static let bankFront = Color(light: 0xF8FBFF, dark: 0x1A2352)
    }
}
