import SwiftUI

/// A small flat cup in a drink's colour: the cups on Today, lists and the rows in Days.
struct CupIcon: View {
    let style: CupStyle
    let color: UInt32

    var body: some View {
        let tint = Color(light: color, dark: color)
        let rim = Color(light: HexColor.mix(color, towards: 0x13253F, by: 0.25), dark: HexColor.mix(color, towards: 0x000000, by: 0.25))
        ZStack {
            CupBody(style: style).fill(tint)
            CupBody(style: style)
                .fill(Color.white.opacity(0.28))
                .mask(alignment: .top) {
                    Rectangle().frame(height: 9).frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, style == .mug || style == .takeaway ? 6 : 1)
                }
            CupAccessory(style: style).fill(rim)
        }
        .aspectRatio(0.8, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
