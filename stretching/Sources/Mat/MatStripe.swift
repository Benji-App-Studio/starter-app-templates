import SwiftUI

/// One stripe of a mat: a colour and how wide it is next to the others.
struct MatStripe: Hashable {
    var color: Color
    var weight: Double

    /// Plain cotton: the part of a program that is still to come.
    static let undyed = Color(light: 0xE4DACB, dark: 0x3B3041)
}
