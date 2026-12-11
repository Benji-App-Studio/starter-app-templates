import SwiftUI

/// The drawn head with its zones. Picked zones fill with the accent; the rest show a faint outline
/// so the person can see where to tap. Each zone is its own button for VoiceOver.
struct HeadDiagram: View {
    let side: PainZone.Side
    let selected: Set<PainZone>
    let toggle: (PainZone) -> Void

    var body: some View {
        ZStack {
            HeadOutline(side: side)
                .fill(Theme.surface)
            HeadOutline(side: side)
                .stroke(Theme.muted, lineWidth: Theme.Stroke.head)
            ForEach(PainZone.zones(on: side)) { zone in
                let isOn = selected.contains(zone)
                Button {
                    toggle(zone)
                } label: {
                    HeadZoneShape(zone: zone)
                        .fill(isOn ? Theme.accent.opacity(0.8) : Theme.accentSoft.opacity(0.35))
                        .overlay {
                            HeadZoneShape(zone: zone)
                                .stroke(isOn ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                        }
                        .contentShape(HeadZoneShape(zone: zone))
                }
                .buttonStyle(.plain)
                .motion(Motion.quick, value: isOn)
                .accessibilityLabel(zone.title)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            HeadDetails(side: side)
                .stroke(Theme.muted.opacity(0.7), style: StrokeStyle(lineWidth: Theme.Stroke.selected, lineCap: .round))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: Theme.Size.head)
    }
}
