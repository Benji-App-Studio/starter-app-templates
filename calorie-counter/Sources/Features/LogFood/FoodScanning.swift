import Foundation

/// Where the version-two scanner plugs in. Nil in this version: logging is by list or by hand.
enum FoodScanning {
    static let scanner: (any FoodScanner)? = nil
}
