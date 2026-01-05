//
//  CreateProfileView.swift
//  SweatMates
//

import SwiftUI

struct CreateProfileView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var name = ""
    @State private var selectedEmoji = "💪"
    @State private var showAddMembers = false

    let emojis = ["💪", "🔥", "⚡️", "🏃", "🏋️", "🤸", "🧘", "🚴", "🏊", "🤾", "⛹️", "🧗"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Text("create your profile")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 60)

                Spacer()

                VStack(spacing: 25) {
                    // Emoji selector
                    VStack(spacing: 15) {
                        Text(selectedEmoji)
                            .font(.system(size: 80))

                        Text("pick your vibe")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                            ForEach(emojis, id: \.self) { emoji in
                                Button {
                                    selectedEmoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 36))
                                        .padding(8)
                                        .background(
                                            selectedEmoji == emoji ?
                                            Color.white.opacity(0.3) : Color.clear
                                        )
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Name input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("what's your name?")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        TextField("", text: $name, prompt: Text("enter name").foregroundColor(.white.opacity(0.5)))
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .textInputAutocapitalization(.words)
                    }
                    .padding(.horizontal, 40)
                }

                Spacer()

                // Continue button
                Button {
                    createProfile()
                } label: {
                    Text("continue")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "667eea"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(name.isEmpty ? Color.white.opacity(0.5) : Color.white)
                        .cornerRadius(16)
                }
                .disabled(name.isEmpty)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showAddMembers) {
            AddMembersView()
        }
    }

    private func createProfile() {
        _ = dataManager.createUser(name: name, emoji: selectedEmoji)
        showAddMembers = true
    }
}

#Preview {
    CreateProfileView()
}
