import SwiftUI

/// The faint scattered bones behind onboarding's welcome, the paywall, lesson openers and the quieter
/// tabs: a few in the top-right corner and a few along the bottom, never behind the main content.
/// Decorative only: hidden from VoiceOver and never takes touches.
struct BoneBackdrop: View {
    enum Placement {
        /// Top-right cluster and a bottom row (welcome, paywall, lesson openers).
        case full
        /// Only the top-right cluster (tab pages, settings, sheets with a header).
        case top
    }

    var placement: Placement = .full

    /// x and y in unit space of the container, width in points, rotation in degrees.
    private struct Bone {
        let x: CGFloat
        let y: CGFloat
        let width: CGFloat
        let angle: Double
    }

    private static let top: [Bone] = [
        Bone(x: 0.70, y: 0.025, width: 34, angle: -38),
        Bone(x: 0.93, y: 0.06, width: 44, angle: 32),
        Bone(x: 0.80, y: 0.125, width: 30, angle: 78),
        Bone(x: 0.97, y: 0.185, width: 36, angle: -20),
    ]

    private static let bottom: [Bone] = [
        Bone(x: 0.06, y: 0.9, width: 40, angle: -42),
        Bone(x: 0.24, y: 0.965, width: 32, angle: 18),
        Bone(x: 0.84, y: 0.955, width: 38, angle: -28),
        Bone(x: 0.98, y: 0.87, width: 30, angle: 64),
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(Array(bones.enumerated()), id: \.offset) { _, bone in
                BoneShape()
                    .fill(Theme.bone)
                    .frame(width: bone.width, height: bone.width * 0.42)
                    .rotationEffect(.degrees(bone.angle))
                    .position(x: proxy.size.width * bone.x, y: proxy.size.height * bone.y)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var bones: [Bone] {
        placement == .full ? Self.top + Self.bottom : Self.top
    }
}

extension View {
    /// The page colour with the faint bone pattern on it, behind the whole screen.
    func boneBackground(_ placement: BoneBackdrop.Placement = .full) -> some View {
        background {
            ZStack {
                Theme.background.ignoresSafeArea()
                BoneBackdrop(placement: placement)
            }
        }
    }
}
