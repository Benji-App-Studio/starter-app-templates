import SwiftUI

/// The top of the Progress tab: the sky, the hills, Nimbus on them, and the counter over his head. The
/// sky clears with every smoke-free day, and the sun stands where it stands outside. A tap on Nimbus
/// makes him walk on and say something new.
struct ProgressScene: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isInFront) private var isInFront
    /// The clouds are closed when the page opens and part right after.
    @State private var isClear = false
    @State private var steps = 0

    var body: some View {
        SnapshotReader { math, snapshot in
            VStack(spacing: 0) {
                SceneTopBar(snapshot: snapshot)
                CounterView(math: math)
                    .padding(.top, Theme.Spacing.md)
                Spacer(minLength: Theme.Spacing.lg)
                SceneMascot(line: line, art: art(math), steps: steps, onTap: walk)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.sceneGround)
            .background { sky(math) }
        }
        .task {
            guard !isClear else { return }
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(Motion.reduced(Motion.clearing, reduceMotion: reduceMotion)) { isClear = true }
        }
    }

    private func sky(_ math: QuitMath) -> some View {
        SkyScene(haze: isClear || reduceMotion ? haze(math) : 1, sun: sun(math.now), walk: Double(steps) * 0.34, headroom: Theme.Size.sceneSpare, softness: 1, isStill: !isInFront)
            // More sky above the page, for when it is pulled down; and the hills stay behind the scroll.
            .padding(.top, -Theme.Size.sceneSpare)
            .visualEffect { [spare = Theme.Size.sceneSpare] effect, proxy in
                effect.offset(y: max(0, -proxy.frame(in: .scrollView).minY - spare) * 0.35)
            }
            .animation(Motion.reduced(Motion.sky, reduceMotion: reduceMotion), value: steps)
    }

    /// Half cloudy on the first day, almost clear after a month.
    private func haze(_ math: QuitMath) -> Double {
        math.hasQuit ? 0.12 + 0.46 * exp(-math.days / 9) : 0.62
    }

    /// Sunrise at six, sunset at eight in the evening.
    private func sun(_ now: Date) -> Double {
        let time = Calendar.current.dateComponents([.hour, .minute], from: now)
        let hour = Double(time.hour ?? 12) + Double(time.minute ?? 0) / 60
        return min(0.86, max(0.14, (hour - 6) / 14))
    }

    private var line: String {
        if model.showsAvatarTip { return "Tap your avatar up there to make it yours!" }
        let lines = Affirmations.all
        let day = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        return lines[(day + steps) % lines.count]
    }

    private func art(_ math: QuitMath) -> Art {
        if model.showsAvatarTip { return .nimbusPoint }
        guard math.hasQuit else { return .nimbusThink }
        return [.nimbusThumbs, .nimbusWave, .nimbusHeart][steps % 3]
    }

    private func walk() {
        model.showsAvatarTip = false
        steps += 1
    }
}
