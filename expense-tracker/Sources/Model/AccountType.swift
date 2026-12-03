import Foundation

nonisolated enum AccountType: String, CaseIterable, Identifiable, Codable, Sendable {
    case checking, cash, creditCard, debitCard, otherSpending
    case savings, emergencyFund, investment, otherSavings
    case creditCardDebt, homeLoan, studentLoan, carLoan, personalLoan, medicalDebt, mortgage, otherDebt

    var id: String { rawValue }

    var group: AccountGroup {
        switch self {
        case .checking, .cash, .creditCard, .debitCard, .otherSpending: .spending
        case .savings, .emergencyFund, .investment, .otherSavings: .savings
        default: .debt
        }
    }

    var title: String {
        switch self {
        case .checking: "Checking"
        case .cash: "Cash"
        case .creditCard: "Credit Card"
        case .debitCard: "Debit Card"
        case .otherSpending, .otherSavings, .otherDebt: "Other"
        case .savings: "Savings"
        case .emergencyFund: "Emergency Fund"
        case .investment: "Investment"
        case .creditCardDebt: "Credit Card"
        case .homeLoan: "Home Loan"
        case .studentLoan: "Student Loan"
        case .carLoan: "Car Loan"
        case .personalLoan: "Personal Loan"
        case .medicalDebt: "Medical Debt"
        case .mortgage: "Mortgage"
        }
    }

    var symbol: String {
        switch self {
        case .checking: "building.columns"
        case .cash: "banknote"
        case .creditCard, .creditCardDebt: "creditcard"
        case .debitCard: "creditcard.and.123"
        case .otherSpending, .otherSavings: "wallet.bifold"
        case .savings: "dollarsign.bank.building"
        case .emergencyFund: "cross.case"
        case .investment: "chart.line.uptrend.xyaxis"
        case .homeLoan, .mortgage: "house"
        case .studentLoan: "graduationcap"
        case .carLoan: "car"
        case .personalLoan: "person"
        case .medicalDebt: "stethoscope"
        case .otherDebt: "doc.text"
        }
    }

    static func types(in group: AccountGroup) -> [AccountType] {
        allCases.filter { $0.group == group }
    }
}
