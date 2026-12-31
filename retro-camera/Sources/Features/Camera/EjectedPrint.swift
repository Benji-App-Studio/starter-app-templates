import UIKit

/// The print of the shot just taken, on its way from the camera to the last-print button.
struct EjectedPrint: Equatable {
    let id: UUID
    let image: UIImage
    /// A print without a border gets a thin paper edge, so it reads as a print over the viewfinder.
    let hasBorder: Bool
}
