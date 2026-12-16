import SwiftUI

/// The colours of the content tiles on Explore and Wellbeing: each course, command, article and
/// sound gets one, picked by its place in the library so it never changes between launches and neighbours differ. All take white text at
/// 4.5:1 or better, and keep that in dark mode.
enum TilePalette {
    static let colors: [Color] = [
        Color(light: 0xB4532F, dark: 0x8A3F23), // clay
        Color(light: 0x5B7A2C, dark: 0x445C21), // olive
        Color(light: 0x7B3F6F, dark: 0x5E3055), // plum
        Color(light: 0x1F6E74, dark: 0x185558), // teal
        Color(light: 0x4B50A6, dark: 0x3A3E82), // indigo
        Color(light: 0xA33A5B, dark: 0x7E2D47), // berry
        Color(light: 0x2C63A6, dark: 0x214B7E), // ocean
        Color(light: 0x8C5A1E, dark: 0x6B4417), // toffee
    ]

    /// The colour for an item's place in its library list. Neighbours on a rail or in a grid are
    /// next to each other in the list, so they never share a colour.
    static func color(at index: Int) -> Color {
        colors[index % colors.count]
    }
}
