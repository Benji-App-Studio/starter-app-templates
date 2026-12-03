import Foundation

enum QuizKind {
    case welcome
    case carousel
    case name
    case choice(QuizQuestion)
    case body
    case target
    case dietChart
    case eventDate
    case consent
    case account
    case loader
    case quote
    case prediction(update: Int)
    case info(QuizInfo)
    case invite
    case science
    case program
    case guarantee
}
