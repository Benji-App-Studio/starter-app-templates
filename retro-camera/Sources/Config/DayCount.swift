/// "1 day" or "3 days", for the trial.
enum DayCount {
    static func text(_ days: Int) -> String {
        days == 1 ? "1 day" : "\(days) days"
    }
}
