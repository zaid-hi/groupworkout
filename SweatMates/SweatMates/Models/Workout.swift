//
//  Workout.swift
//  SweatMates
//

import Foundation

struct Workout: Identifiable, Codable {
    let id: UUID
    let userID: UUID
    let date: Date
    let photoFileName: String
    var caption: String?

    init(id: UUID = UUID(), userID: UUID, date: Date = Date(), photoFileName: String, caption: String? = nil) {
        self.id = id
        self.userID = userID
        self.date = date
        self.photoFileName = photoFileName
        self.caption = caption
    }
}
