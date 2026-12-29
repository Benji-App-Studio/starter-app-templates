import SwiftUI

/// The sage toaster-oven timer: the minutes in its window, a knob that slides along its track.
/// Steps of five minutes with a tick of haptics each; VoiceOver adjusts it with swipes.
struct TimerDevice: View {
    @Binding var minutes: Int
    let range: ClosedRange<Int>
    let step: Int
    var caption = "MINUTES"

    /// Window and track positions inside the art, as fractions of its size.
    private static let window = CGRect(x: 0.17, y: 0.21, width: 0.66, height: 0.33)
    private static let track = CGRect(x: 0.2, y: 0.655, width: 0.6, height: 0.07)

    var body: some View {
        Image(decorative: "ui-timer")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: Theme.Size.timerDevice)
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size
                    let window = Self.window
                    let track = Self.track
                    VStack(spacing: 0) {
                        Text(String(format: "%02d:00", minutes))
                            .font(Theme.Typeface.display)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: Double(minutes)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                        Text(caption)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.inkSoft)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Typeface.fit)
                    }
                    .padding(.vertical, Theme.Spacing.xxs)
                    .frame(width: window.width * size.width, height: window.height * size.height)
                    .position(x: window.midX * size.width, y: window.midY * size.height)

                    knob
                        .position(x: track.minX * size.width + fraction * track.width * size.width, y: track.midY * size.height)

                    Color.clear
                        .contentShape(Rectangle())
                        .frame(width: track.width * size.width + Theme.Size.hit, height: Theme.Size.hit)
                        .position(x: track.midX * size.width, y: track.midY * size.height)
                        .gesture(
                            DragGesture(minimumDistance: 0).onChanged { value in
                                set(fraction: (value.location.x - Theme.Size.hit / 2) / (track.width * size.width))
                            }
                        )
                }
            }
            .animation(Motion.quick, value: minutes)
            // A tick per five-minute step. `.increase`/`.decrease` would read better for a slider,
            // but they only play on watchOS.
            .sensoryFeedback(.selection, trigger: minutes)
            .accessibilityElement()
            .accessibilityLabel(caption.capitalized)
            .accessibilityValue("\(minutes) minutes")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: minutes = min(range.upperBound, minutes + step)
                case .decrement: minutes = max(range.lowerBound, minutes - step)
                @unknown default: break
                }
            }
    }

    private var fraction: CGFloat {
        CGFloat(minutes - range.lowerBound) / CGFloat(range.upperBound - range.lowerBound)
    }

    private func set(fraction share: CGFloat) {
        let clamped = min(max(share, 0), 1)
        let raw = Double(range.lowerBound) + Double(clamped) * Double(range.upperBound - range.lowerBound)
        let stepped = Int((raw / Double(step)).rounded()) * step
        minutes = min(max(stepped, range.lowerBound), range.upperBound)
    }

    private var knob: some View {
        Circle()
            .fill(Theme.coral)
            .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
            .frame(width: 30, height: 30)
            .allowsHitTesting(false)
    }
}
