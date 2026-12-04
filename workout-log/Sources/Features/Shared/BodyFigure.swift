import CoreGraphics

/// The front and back body figures, drawn from rounded blocks. Code-drawn so every muscle region
/// lines up exactly with the fill the ranks and recovery screens give it.
enum BodyFigure {
    static let unitSize = CGSize(width: 100, height: 200)

    static let front: [BodyPart] = [
        BodyPart(nil, 40, 2, 20, 24, corner: 10),
        BodyPart(nil, 45, 25, 10, 9, corner: 3),
        BodyPart(.shoulders, 21, 33, 17, 17, corner: 8),
        BodyPart(.shoulders, 62, 33, 17, 17, corner: 8),
        BodyPart(.chest, 35, 35, 14.5, 21),
        BodyPart(.chest, 50.5, 35, 14.5, 21),
        BodyPart(.arms, 16, 51, 12, 30),
        BodyPart(.arms, 72, 51, 12, 30),
        BodyPart(.arms, 12, 83, 11, 30, corner: 5),
        BodyPart(.arms, 77, 83, 11, 30, corner: 5),
        BodyPart(nil, 11, 115, 10, 10, corner: 5),
        BodyPart(nil, 79, 115, 10, 10, corner: 5),
        BodyPart(.core, 38, 58, 24, 40),
        BodyPart(nil, 36, 99, 28, 10, corner: 4),
        BodyPart(.legs, 34, 110, 15, 46, corner: 7),
        BodyPart(.legs, 51, 110, 15, 46, corner: 7),
        BodyPart(.legs, 36, 158, 12, 36),
        BodyPart(.legs, 52, 158, 12, 36)
    ]

    static let back: [BodyPart] = [
        BodyPart(nil, 40, 2, 20, 24, corner: 10),
        BodyPart(.back, 39, 25, 22, 12, corner: 5),
        BodyPart(.shoulders, 21, 33, 17, 17, corner: 8),
        BodyPart(.shoulders, 62, 33, 17, 17, corner: 8),
        BodyPart(.back, 33, 39, 16, 36),
        BodyPart(.back, 51, 39, 16, 36),
        BodyPart(.arms, 16, 51, 12, 30),
        BodyPart(.arms, 72, 51, 12, 30),
        BodyPart(.arms, 12, 83, 11, 30, corner: 5),
        BodyPart(.arms, 77, 83, 11, 30, corner: 5),
        BodyPart(nil, 11, 115, 10, 10, corner: 5),
        BodyPart(nil, 79, 115, 10, 10, corner: 5),
        BodyPart(.core, 40, 77, 20, 21),
        BodyPart(.legs, 35, 99, 30, 16, corner: 8),
        BodyPart(.legs, 34, 116, 15, 40, corner: 7),
        BodyPart(.legs, 51, 116, 15, 40, corner: 7),
        BodyPart(.legs, 36, 158, 12, 36),
        BodyPart(.legs, 52, 158, 12, 36)
    ]
}
