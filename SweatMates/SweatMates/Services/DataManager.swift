//
//  DataManager.swift
//  SweatMates
//

import Foundation

class DataManager: ObservableObject {
    static let shared = DataManager()

    @Published var currentUser: User?
    @Published var group: Group?
    @Published var members: [User] = []
    @Published var workouts: [Workout] = []

    private let userDefaultsKey = "SweatMatesData"

    init() {
        loadData()
    }

    // MARK: - Data Persistence

    func saveData() {
        let data = AppData(
            currentUser: currentUser,
            group: group,
            members: members,
            workouts: workouts
        )

        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }

    func loadData() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode(AppData.self, from: data) {
            currentUser = decoded.currentUser
            group = decoded.group
            members = decoded.members
            workouts = decoded.workouts
        }
    }

    func resetData() {
        currentUser = nil
        group = nil
        members = []
        workouts = []
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }

    // MARK: - User Management

    func createUser(name: String, emoji: String) -> User {
        let user = User(name: name, emoji: emoji)
        currentUser = user
        members.append(user)
        saveData()
        return user
    }

    func addMember(name: String, emoji: String) -> User {
        let user = User(name: name, emoji: emoji)
        members.append(user)
        saveData()
        return user
    }

    func getUser(by id: UUID) -> User? {
        return members.first(where: { $0.id == id })
    }

    // MARK: - Group Management

    func createGroup(name: String, memberIDs: [UUID], weekResetDay: WeekResetDay, wager: Wager) {
        group = Group(name: name, memberIDs: memberIDs, weekResetDay: weekResetDay, wager: wager)
        saveData()
    }

    // MARK: - Workout Management

    func logWorkout(userID: UUID, photoFileName: String, caption: String? = nil) {
        let workout = Workout(userID: userID, photoFileName: photoFileName, caption: caption)
        workouts.append(workout)

        // Update user streak
        if let index = members.firstIndex(where: { $0.id == userID }) {
            members[index].logWorkout()
        }

        saveData()
    }

    func getWorkouts(for userID: UUID) -> [Workout] {
        return workouts.filter { $0.userID == userID }.sorted { $0.date > $1.date }
    }

    func getAllWorkouts() -> [Workout] {
        return workouts.sorted { $0.date > $1.date }
    }

    // MARK: - Weekly Stats

    func getWeeklyStats() -> [WeeklyStats] {
        guard let group = group else { return [] }

        let weekStart = getWeekStartDate(for: Date(), resetDay: group.weekResetDay)

        var stats: [WeeklyStats] = []
        for memberID in group.memberIDs {
            let weekWorkouts = workouts.filter { workout in
                workout.userID == memberID && workout.date >= weekStart
            }
            stats.append(WeeklyStats(userID: memberID, weekStartDate: weekStart, workoutCount: weekWorkouts.count))
        }

        return stats.sorted { $0.workoutCount > $1.workoutCount }
    }

    func getWeekStartDate(for date: Date, resetDay: WeekResetDay) -> Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        components.weekday = resetDay.weekday
        return calendar.date(from: components) ?? date
    }

    func hasLoggedWorkoutToday(userID: UUID) -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return workouts.contains { workout in
            workout.userID == userID &&
            calendar.isDate(workout.date, inSameDayAs: today)
        }
    }
}

// MARK: - AppData Model

struct AppData: Codable {
    let currentUser: User?
    let group: Group?
    let members: [User]
    let workouts: [Workout]
}
