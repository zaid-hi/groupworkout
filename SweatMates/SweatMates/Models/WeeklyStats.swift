//
//  WeeklyStats.swift
//  SweatMates
//

import Foundation

struct WeeklyStats: Identifiable {
    let id = UUID()
    let userID: UUID
    let weekStartDate: Date
    var workoutCount: Int

    init(userID: UUID, weekStartDate: Date, workoutCount: Int = 0) {
        self.userID = userID
        self.weekStartDate = weekStartDate
        self.workoutCount = workoutCount
    }
}
