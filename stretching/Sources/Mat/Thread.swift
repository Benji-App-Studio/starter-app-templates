import SwiftUI

/// The yarn colours of your mat. A class is one stripe in the colour of its kind, so a mat shows at a
/// glance what you have been working on.
extension ClassCategory {
    var thread: Color {
        switch self {
        case .flexibility: Color(light: 0x9358A6, dark: 0xA974BC)
        case .mobility: Color(light: 0xD9835A, dark: 0xDD9470)
        case .splits: Color(light: 0xCF6483, dark: 0xD97C97)
        case .backCare: Color(light: 0x6F9A7C, dark: 0x83AD8F)
        case .desk: Color(light: 0xDFAE4F, dark: 0xE0B663)
        case .recovery: Color(light: 0x5F87B3, dark: 0x7A9FC7)
        case .relax: Color(light: 0x5D5A9A, dark: 0x8482BE)
        }
    }
}
