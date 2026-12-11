import Foundation

/// One item on the "Your first steps" checklist.
enum JourneyStep: String, CaseIterable, Identifiable {
    case firstRecord, questions, reminder, reports, doctorReport

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstRecord: "Log your first attack"
        case .questions: "Answer two quick questions"
        case .reminder: "Set a daily diary reminder"
        case .reports: "Look at your reports"
        case .doctorReport: "Make a report for your doctor"
        }
    }

    var symbol: String {
        switch self {
        case .firstRecord: "bolt"
        case .questions: "questionmark.bubble"
        case .reminder: "bell"
        case .reports: "chart.bar.xaxis"
        case .doctorReport: "doc.text"
        }
    }
}
