import Foundation

/// The units the family picked in Settings, handed to everything that writes a measurement out.
struct Units: Equatable {
    var volume: VolumeUnit
    var body: BodyUnit
    var temperature: TemperatureUnit

    /// What people in the phone's region use.
    static var regional: Units {
        let us = Locale.current.measurementSystem == .us
        return Units(volume: us ? .oz : .ml, body: us ? .us : .metric, temperature: us ? .fahrenheit : .celsius)
    }

    /// What the app used before the units could be picked. People who update keep it.
    static var beforeSettings: Units {
        Units(volume: .ml, body: .metric, temperature: regional.temperature)
    }
}
