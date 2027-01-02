import Foundation

/// A time in the narrow space beside the candle: "7 PM" on the hour, "7:30 PM" otherwise, in the clock of the phone.
enum CandleTime {
    static func short(_ date: Date) -> String {
        Calendar.current.component(.minute, from: date) == 0
            ? date.formatted(.dateTime.hour())
            : date.formatted(date: .omitted, time: .shortened)
    }
}
