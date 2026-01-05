//
//  Wager.swift
//  SweatMates
//

import Foundation

enum WagerType: String, Codable, CaseIterable {
    case dinner = "Buy Dinner 🍽️"
    case money = "Pay Up 💰"
    case romanticFavor = "Romantic Favor 💕"
    case coffeeRun = "Coffee Run ☕️"
    case cleaningDuty = "Cleaning Duty 🧹"
    case custom = "Custom"

    var emoji: String {
        switch self {
        case .dinner: return "🍽️"
        case .money: return "💰"
        case .romanticFavor: return "💕"
        case .coffeeRun: return "☕️"
        case .cleaningDuty: return "🧹"
        case .custom: return "✨"
        }
    }
}

struct Wager: Codable {
    var type: WagerType
    var customDescription: String?
    var moneyAmount: Double?

    init(type: WagerType, customDescription: String? = nil, moneyAmount: Double? = 5.0) {
        self.type = type
        self.customDescription = customDescription
        self.moneyAmount = moneyAmount
    }

    var displayText: String {
        switch type {
        case .money:
            let amount = moneyAmount ?? 5.0
            return "Pay $\(Int(amount))"
        case .custom:
            return customDescription ?? "Custom Wager"
        default:
            return type.rawValue
        }
    }
}
