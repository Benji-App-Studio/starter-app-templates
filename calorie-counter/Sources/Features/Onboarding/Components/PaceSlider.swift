import SwiftUI

/// A three-stop pace slider on a thick track: the chosen stop and every slower one take the section
/// colour, faster ones stay muted. Drag or tap anywhere on the track; VoiceOver gets a real slider.
struct PaceSlider: View {
    @Binding var value: Double
    var tint: Color = Theme.accent

    private let stops = [("tortoise", "Slowly but surely"), ("figure.walk", "In the middle"), ("hare", "As fast as possible")]
    private var index: Int { Int(value.rounded()) }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                ForEach(stops.indices, id: \.self) { stop in
                    Image(systemName: stops[stop].0)
                        .font(.title2)
                        .foregroundStyle(stop <= index ? tint : Theme.muted)
                        .frame(maxWidth: .infinity, alignment: alignment(stop))
                }
            }
            track
            HStack(alignment: .top) {
                ForEach(stops.indices, id: \.self) { stop in
                    Text(stops[stop].1)
                        .font(stop == index ? Theme.Typeface.body.weight(.semibold) : Theme.Typeface.body)
                        .foregroundStyle(stop <= index ? Theme.ink : Theme.muted)
                        .multilineTextAlignment(textAlignment(stop))
                        .frame(maxWidth: .infinity, alignment: alignment(stop))
                }
            }
        }
        .accessibilityRepresentation {
            Slider(value: $value, in: 0...2, step: 1) { Text("Pace") }
                .accessibilityValue(stops[index].1)
        }
        .sensoryFeedback(.selection, trigger: index)
        .animation(Motion.quick, value: index)
    }

    private var track: some View {
        GeometryReader { proxy in
            let thumb = Theme.Size.paceThumb
            let usable = proxy.size.width - thumb
            let x = usable * CGFloat(index) / 2
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                    .frame(height: Theme.Size.paceTrack)
                Capsule().fill(tint.opacity(0.3))
                    .frame(width: x + thumb, height: Theme.Size.paceTrack)
                Circle().fill(tint)
                    .overlay {
                        HStack(spacing: 3) {
                            ForEach(0..<3, id: \.self) { _ in
                                Capsule().fill(.white).frame(width: 2, height: 10)
                            }
                        }
                    }
                    .frame(width: thumb, height: thumb)
                    .offset(x: x)
            }
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let raw = (drag.location.x - thumb / 2) / max(usable, 1) * 2
                value = Double(min(max(Int(raw.rounded()), 0), 2))
            })
        }
        .frame(height: Theme.Size.target)
    }

    private func alignment(_ stop: Int) -> Alignment {
        [.leading, .center, .trailing][stop]
    }

    private func textAlignment(_ stop: Int) -> TextAlignment {
        [.leading, .center, .trailing][stop]
    }
}
