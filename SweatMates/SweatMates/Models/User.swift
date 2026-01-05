//
//  User.swift
//  SweatMates
//

import Foundation

struct User: Identifiable, Codable {
    let id: UUID
    var name: String
    var emoji: String
    var currentStreak: Int
    var longestStreak: Int
    var totalWorkouts: Int
    var lastWorkoutDate: Date?

    init(id: UUID = UUID(), name: String, emoji: String = "💪") {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.currentStreak = 0
        self.longestStreak = 0
        self.totalWorkouts = 0
        self.lastWorkoutDate = nil
    }

    mutating func logWorkout(date: Date = Date()) {
        totalWorkouts += 1

        // Check if workout maintains streak
        if let lastDate = lastWorkoutDate {
            let calendar = Calendar.current
            let daysDifference = calendar.dateComponents([.day], from: calendar.startOfDay(for: lastDate), to: calendar.startOfDay(for: date)).day ?? 0

            if daysDifference == 1 {
                // Consecutive day - increment streak
                currentStreak += 1
            } else if daysDifference == 0 {
                // Same day - don't change streak
            } else {
                // Streak broken - reset to 1
                currentStreak = 1
            }
        } else {
            // First workout
            currentStreak = 1
        }

        lastWorkoutDate = date
        longestStreak = max(longestStreak, currentStreak)
    }
}
