//
//  HomeView.swift
//  SweatMates
//

import SwiftUI

struct HomeView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var showCamera = false
    @State private var showGallery = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient background
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 25) {
                        // Header
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(dataManager.group?.name ?? "SweatMates")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)

                                Text("keep the streak alive")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.white.opacity(0.8))
                            }

                            Spacer()

                            Button {
                                showSettings = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.top, 60)

                        // Weekly Leaderboard
                        WeeklyLeaderboardCard()
                            .padding(.horizontal, 30)

                        // Members Grid
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                            ForEach(dataManager.members) { member in
                                MemberCard(member: member)
                            }
                        }
                        .padding(.horizontal, 30)

                        // Wager Info
                        if let wager = dataManager.group?.currentWager {
                            WagerCard(wager: wager)
                                .padding(.horizontal, 30)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.bottom, 120)
                }

                // Floating action buttons
                VStack {
                    Spacer()

                    HStack(spacing: 15) {
                        // Gallery button
                        Button {
                            showGallery = true
                        } label: {
                            HStack {
                                Image(systemName: "photo.stack.fill")
                                    .font(.system(size: 20))
                                Text("gallery")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(Color(hex: "667eea"))
                            .padding(.vertical, 15)
                            .padding(.horizontal, 25)
                            .background(Color.white)
                            .cornerRadius(25)
                            .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
                        }

                        // Log workout button
                        Button {
                            showCamera = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 22))
                                Text("log workout")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 18)
                            .padding(.horizontal, 30)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "f093fb"), Color(hex: "f5576c")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(30)
                            .shadow(color: .black.opacity(0.3), radius: 15, y: 8)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarBackButtonHidden(true)
            .sheet(isPresented: $showCamera) {
                CameraView()
            }
            .sheet(isPresented: $showGallery) {
                GalleryView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
}

struct MemberCard: View {
    let member: User

    var body: some View {
        VStack(spacing: 12) {
            Text(member.emoji)
                .font(.system(size: 48))

            Text(member.name)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            VStack(spacing: 4) {
                Text("\(member.currentStreak)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("day streak")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
            }

            HStack(spacing: 15) {
                VStack(spacing: 2) {
                    Text("\(member.totalWorkouts)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("total")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }

                VStack(spacing: 2) {
                    Text("\(member.longestStreak)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("best")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
}

struct WeeklyLeaderboardCard: View {
    @StateObject private var dataManager = DataManager.shared

    var weeklyStats: [WeeklyStats] {
        dataManager.getWeeklyStats()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("this week's scoreboard")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Spacer()

                Text("🏆")
                    .font(.system(size: 28))
            }

            ForEach(Array(weeklyStats.enumerated()), id: \.element.id) { index, stat in
                if let member = dataManager.getUser(by: stat.userID) {
                    HStack {
                        Text("\(index + 1)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .frame(width: 30)

                        Text(member.emoji)
                            .font(.system(size: 24))

                        Text(member.name)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)

                        Spacer()

                        HStack(spacing: 4) {
                            Text("\(stat.workoutCount)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            Text("workouts")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .padding()
                    .background(
                        index == 0 ?
                        Color.white.opacity(0.25) :
                        Color.white.opacity(0.1)
                    )
                    .cornerRadius(12)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.15))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
}

struct WagerCard: View {
    let wager: Wager

    var body: some View {
        HStack {
            Text(wager.type.emoji)
                .font(.system(size: 32))

            VStack(alignment: .leading, spacing: 4) {
                Text("the stakes")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))

                Text(wager.displayText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            Spacer()
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(hex: "f093fb").opacity(0.3), Color(hex: "f5576c").opacity(0.3)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView()
}
