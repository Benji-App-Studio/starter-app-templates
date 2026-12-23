import SwiftUI

/// One tappable area: an ellipse in the zone's rectangle, trimmed to the head outline.
struct HeadZoneShape: Shape {
    let zone: PainZone

    nonisolated func path(in rect: CGRect) -> Path {
        let unit = zone.rect
        let area = CGRect(x: rect.minX + unit.minX * rect.width, y: rect.minY + unit.minY * rect.height,
                          width: unit.width * rect.width, height: unit.height * rect.height)
        let ellipse = Path(ellipseIn: area)
        return ellipse.intersection(HeadOutline(side: zone.side).path(in: rect))
    }
}
