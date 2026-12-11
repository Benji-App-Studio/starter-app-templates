import Foundation

/// A button at the end of a lesson that takes you to the part of the app it talks about.
enum LessonAction: Hashable {
    case log, records, reports, doctorReport, reminders

    var title: String {
        switch self {
        case .log: "Log an attack"
        case .records: "Open Records"
        case .reports: "Open Reports"
        case .doctorReport: "Make a report for your doctor"
        case .reminders: "Set a reminder"
        }
    }
}
