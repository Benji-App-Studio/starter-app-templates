/// A length in minutes, read and changed as the two wheels of `DurationWheel` show it.
extension Int {
    var wholeHours: Int {
        get { self / 60 }
        set { self = newValue * 60 + self % 60 }
    }

    /// The minutes past the hour, in quarters.
    var quarterHour: Int {
        get { self % 60 / 15 * 15 }
        set { self = self / 60 * 60 + newValue }
    }
}
