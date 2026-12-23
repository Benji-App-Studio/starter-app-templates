import Observation

/// What the log sheet's keyboard bar shows: the fl oz / mL switch appears only while an amount is focused.
@Observable
final class KeypadModel {
    var showsVolumeUnit = false
}
