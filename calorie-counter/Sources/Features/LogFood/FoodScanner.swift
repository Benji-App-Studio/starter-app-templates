import Foundation

/// Version-two hook for photo logging, kept from the React Native template. Nothing implements it in
/// this version, so no scan button shows and the app asks for no camera permission.
///
/// To add scanning: write a type that owns the camera and the vision call, return its estimate from
/// `scan()` (nil when the person cancels), set `FoodScanning.scanner` to it, and add
/// `NSCameraUsageDescription` to `project.yml`. The log sheet then shows a button with `label` and
/// fills the by-hand form with the estimate.
protocol FoodScanner {
    /// Button label on the log sheet, e.g. "Scan a photo".
    var label: String { get }
    func scan() async -> FoodEstimate?
}
