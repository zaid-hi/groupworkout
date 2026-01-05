//
//  AddMembersView.swift
//  SweatMates
//

import SwiftUI

struct AddMembersView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var memberName = ""
    @State private var memberEmoji = "🔥"
    @State private var showSetupGroup = false

    let emojis = ["💪", "🔥", "⚡️", "🏃", "🏋️", "🤸", "🧘", "🚴", "🏊", "🤾", "⛹️", "🧗"]

    var otherMembers: [User] {
        dataManager.members.filter { $0.id != dataManager.currentUser?.id }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 25) {
                Text("add your squad")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 60)

                Text("couples or groups, we don't judge")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))

                // Current members
                if !otherMembers.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("the crew")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        ForEach(otherMembers) { member in
                            HStack {
                                Text(member.emoji)
                                    .font(.system(size: 28))
                                Text(member.name)
                                    .font(.system(size: 18, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 40)
                }

                Spacer()

                // Add member form
                VStack(spacing: 20) {
                    VStack(spacing: 15) {
                        Text(memberEmoji)
                            .font(.system(size: 60))

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                            ForEach(emojis, id: \.self) { emoji in
                                Button {
                                    memberEmoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 28))
                                        .padding(6)
                                        .background(
                                            memberEmoji == emoji ?
                                            Color.white.opacity(0.3) : Color.clear
                                        )
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        TextField("", text: $memberName, prompt: Text("member name").foregroundColor(.white.opacity(0.5)))
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .textInputAutocapitalization(.words)
                    }
                    .padding(.horizontal, 40)

                    Button {
                        addMember()
                    } label: {
                        Text("add member")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "667eea"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(memberName.isEmpty ? Color.white.opacity(0.5) : Color.white)
                            .cornerRadius(12)
                    }
                    .disabled(memberName.isEmpty)
                    .padding(.horizontal, 40)
                }

                Spacer()

                // Continue button
                Button {
                    showSetupGroup = true
                } label: {
                    Text(otherMembers.isEmpty ? "skip for now" : "continue to setup")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 2)
                        )
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showSetupGroup) {
            SetupGroupView()
        }
    }

    private func addMember() {
        _ = dataManager.addMember(name: memberName, emoji: memberEmoji)
        memberName = ""
        memberEmoji = "🔥"
    }
}

#Preview {
    AddMembersView()
}
