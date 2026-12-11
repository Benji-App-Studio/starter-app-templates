import SwiftUI

/// Where it hurts, on a drawn head that turns between front and back.
struct LocationStep: View {
    @Bindable var draft: LogDraft
    @State private var side: PainZone.Side = .front

    var body: some View {
        StepPage(question: "Where does it hurt?", hint: "Tap every area that hurts. Left and right are your own.") {
            Picker("View", selection: $side) {
                ForEach(PainZone.Side.allCases) { side in
                    Text(side.title).tag(side)
                }
            }
            .pickerStyle(.segmented)
            HeadDiagram(side: side, selected: draft.zones, toggle: draft.toggle)
                .id(side)
                .transition(.opacity)
                .frame(maxWidth: .infinity)
            if draft.zones.isEmpty {
                Text("Nothing picked yet")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.faint)
            } else {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack {
                        Text("\(draft.zones.count) picked")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Spacer()
                        Button("Clear") { draft.zones = [] }
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .frame(minHeight: Theme.Size.tapTarget)
                    }
                    Text(PainZone.allCases.filter(draft.zones.contains).map(\.title).joined(separator: ", "))
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .card()
            }
        }
        .motion(Motion.screen, value: side)
        .sensoryFeedback(.selection, trigger: draft.zones)
        .sensoryFeedback(.selection, trigger: side)
    }
}
