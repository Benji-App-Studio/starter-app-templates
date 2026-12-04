import SwiftUI

/// The big cup on the add sheet: a pale cup filled to `level` (0 to 1) in the drink's colour, with a
/// light wave on the surface.
struct CupLevel: View {
    let style: CupStyle
    let color: UInt32
    let level: Double

    var body: some View {
        let tint = Color(light: color, dark: color)
        let pale = Color(light: HexColor.mix(color, towards: 0xFFFFFF, by: 0.82), dark: HexColor.mix(color, towards: 0x0D1522, by: 0.7))
        let rim = Color(light: HexColor.mix(color, towards: 0x13253F, by: 0.25), dark: HexColor.mix(color, towards: 0x000000, by: 0.2))
        GeometryReader { geo in
            ZStack {
                CupBody(style: style).fill(pale)
                LevelFill(level: level)
                    .fill(tint)
                    .clipShape(CupBody(style: style))
                CupAccessory(style: style).fill(rim)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .accessibilityHidden(true)
    }
}
