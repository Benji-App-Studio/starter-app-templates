import SwiftUI

/// A guided routine: a few timed poses, played one after another.
struct Routine: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    /// A short line under the summary, e.g. what you need.
    let note: String
    let section: String
    let tint: UInt32
    let tintDark: UInt32
    let poses: [RoutinePose]
    /// Free routines play without Pro.
    var isFree = false

    var minutes: Int { max(1, poses.map(\.seconds).reduce(0, +) / 60) }
    var color: Color { Color(light: tint, dark: tintDark) }
}
