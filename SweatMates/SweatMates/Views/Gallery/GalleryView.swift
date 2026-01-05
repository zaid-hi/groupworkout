//
//  GalleryView.swift
//  SweatMates
//

import SwiftUI

struct GalleryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var selectedFilter: String = "All"

    var filters: [String] {
        ["All"] + dataManager.members.map { $0.name }
    }

    var filteredWorkouts: [Workout] {
        let allWorkouts = dataManager.getAllWorkouts()

        if selectedFilter == "All" {
            return allWorkouts
        } else {
            if let user = dataManager.members.first(where: { $0.name == selectedFilter }) {
                return allWorkouts.filter { $0.userID == user.id }
            }
            return allWorkouts
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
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

                        Text("workout gallery")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        Spacer()

                        Color.clear
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)

                    // Filter pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(filters, id: \.self) { filter in
                                Button {
                                    selectedFilter = filter
                                } label: {
                                    Text(filter)
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(selectedFilter == filter ? Color(hex: "667eea") : .white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(selectedFilter == filter ? Color.white : Color.white.opacity(0.2))
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                    }

                    // Gallery grid
                    if filteredWorkouts.isEmpty {
                        VStack(spacing: 15) {
                            Text("📸")
                                .font(.system(size: 60))

                            Text("no workouts yet")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)

                            Text("start logging to see them here")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2), spacing: 10) {
                                ForEach(filteredWorkouts) { workout in
                                    WorkoutPhotoCard(workout: workout)
                                }
                            }
                            .padding(.horizontal, 30)
                            .padding(.bottom, 30)
                        }
                    }
                }
            }
        }
    }
}

struct WorkoutPhotoCard: View {
    let workout: Workout
    @StateObject private var dataManager = DataManager.shared

    var user: User? {
        dataManager.getUser(by: workout.userID)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Photo
            if let image = PhotoManager.shared.loadPhoto(fileName: workout.photoFileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 180)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.white.opacity(0.5))
                    )
            }

            // User info
            HStack(spacing: 8) {
                if let user = user {
                    Text(user.emoji)
                        .font(.system(size: 18))

                    Text(user.name)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                }

                Spacer()

                Text(workout.date, style: .relative)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
            }

            // Caption
            if let caption = workout.caption {
                Text(caption)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(2)
            }
        }
        .padding(10)
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
    }
}

#Preview {
    GalleryView()
}
