//
//  Group.swift
//  SweatMates
//

import Foundation

enum WeekResetDay: String, Codable, CaseIterable {
    case sunday = "Sunday"
    case monday = "Monday"

    var weekday: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        }
    }
}

struct Group: Identifiable, Codable {
    let id: UUID
    var name: String
    var memberIDs: [UUID]
    var weekResetDay: WeekResetDay
    var currentWager: Wager
    var createdDate: Date

    init(id: UUID = UUID(), name: String, memberIDs: [UUID], weekResetDay: WeekResetDay = .sunday, wager: Wager) {
        self.id = id
        self.name = name
        self.memberIDs = memberIDs
        self.weekResetDay = weekResetDay
        self.currentWager = wager
        self.createdDate = Date()
    }

    var isCouple: Bool {
        return memberIDs.count == 2
    }
}
