//
//  SettingsView.swift
//  SweatMates
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("settings")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Spacer()

                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                    .padding(.bottom, 30)

                    ScrollView {
                        VStack(spacing: 25) {
                            // Group Info Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("group info")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))
                                    .padding(.horizontal, 20)

                                VStack(spacing: 0) {
                                    SettingsRow(
                                        title: "Group Name",
                                        value: dataManager.group?.name ?? "N/A"
                                    )

                                    Divider()
                                        .background(Color.white.opacity(0.2))

                                    SettingsRow(
                                        title: "Week Resets",
                                        value: dataManager.group?.weekResetDay.rawValue ?? "N/A"
                                    )

                                    Divider()
                                        .background(Color.white.opacity(0.2))

                                    SettingsRow(
                                        title: "Current Wager",
                                        value: dataManager.group?.currentWager.displayText ?? "N/A"
                                    )
                                }
                                .background(Color.white.opacity(0.15))
                                .cornerRadius(16)
                            }

                            // Members Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("members (\(dataManager.members.count))")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))
                                    .padding(.horizontal, 20)

                                VStack(spacing: 12) {
                                    ForEach(dataManager.members) { member in
                                        HStack {
                                            Text(member.emoji)
                                                .font(.system(size: 28))

                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(member.name)
                                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                                    .foregroundColor(.white)

                                                Text("\(member.totalWorkouts) workouts • \(member.currentStreak) day streak")
                                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                                    .foregroundColor(.white.opacity(0.7))
                                            }

                                            Spacer()
                                        }
                                        .padding()
                                        .background(Color.white.opacity(0.15))
                                        .cornerRadius(12)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }

                            // About Section
                            VStack(alignment: .leading, spacing: 15) {
                                Text("about")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.9))
                                    .padding(.horizontal, 20)

                                VStack(spacing: 0) {
                                    SettingsRow(
                                        title: "Version",
                                        value: "1.0.0"
                                    )

                                    Divider()
                                        .background(Color.white.opacity(0.2))

                                    SettingsRow(
                                        title: "Total Workouts",
                                        value: "\(dataManager.workouts.count)"
                                    )
                                }
                                .background(Color.white.opacity(0.15))
                                .cornerRadius(16)
                            }

                            // Danger Zone
                            VStack(alignment: .leading, spacing: 15) {
                                Text("danger zone")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.red.opacity(0.9))
                                    .padding(.horizontal, 20)

                                Button {
                                    showResetConfirmation = true
                                } label: {
                                    HStack {
                                        Image(systemName: "trash.fill")
                                            .font(.system(size: 16))
                                        Text("Reset All Data")
                                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.red.opacity(0.6))
                                    .cornerRadius(12)
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .alert("Reset All Data?", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    dataManager.resetData()
                    dismiss()
                }
            } message: {
                Text("This will delete all your workouts, photos, and group data. This action cannot be undone.")
            }
        }
    }
}

struct SettingsRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding()
    }
}

#Preview {
    SettingsView()
}
