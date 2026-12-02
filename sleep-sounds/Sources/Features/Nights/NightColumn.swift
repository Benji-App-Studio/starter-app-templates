import SwiftUI

/// One night in the chart: each stretch that played as a capsule from its start to its end on the
/// clock, lit top to bottom in the hues of its sounds. A night with nothing is a faint thread;
/// tonight, before anything plays, is a dashed outline of the planned night.
struct NightColumn: View {
    let windows: [NightWindow]
    let planned: NightWindow?
    let range: SkyRange

    var body: some View {
        ZStack(alignment: .top) {
            if windows.isEmpty, planned == nil {
                Rectangle()
                    .fill(Theme.hairline)
                    .frame(width: Theme.Stroke.hairline, height: range.height)
            }
            if let planned {
                Capsule()
                    .strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.selected, dash: Theme.Stroke.slotDash))
                    .frame(width: Theme.Size.skyBar, height: range.length(of: planned, minimum: Theme.Size.skyBar))
                    .offset(y: range.y(planned.start))
            }
            ForEach(windows.indices, id: \.self) { index in
                let window = windows[index]
                Capsule()
                    .fill(LinearGradient(colors: Self.colors(window.hues), startPoint: .top, endPoint: .bottom))
                    .stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                    .frame(width: Theme.Size.skyBar, height: range.length(of: window, minimum: Theme.Size.skyBar))
                    .offset(y: range.y(window.start))
            }
        }
        .frame(maxWidth: .infinity, minHeight: range.height, maxHeight: range.height, alignment: .top)
    }

    /// The sounds' hues; a gradient needs two stops, so one hue is repeated.
    private static func colors(_ hues: [UInt32]) -> [Color] {
        let colors = hues.map { Color(hex: $0) }
        switch colors.count {
        case 0: return [Theme.accent, Theme.accent]
        case 1: return colors + colors
        default: return colors
        }
    }
}
