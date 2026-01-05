//
//  SweatMatesApp.swift
//  SweatMates
//
//  Main entry point for the SweatMates app
//

import SwiftUI

@main
struct SweatMatesApp: App {
    @StateObject private var dataManager = DataManager.shared

    var body: some Scene {
        WindowGroup {
            if dataManager.currentUser == nil || dataManager.group == nil {
                WelcomeView()
            } else {
                HomeView()
            }
        }
    }
}
