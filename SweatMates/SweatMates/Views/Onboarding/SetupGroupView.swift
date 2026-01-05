//
//  SetupGroupView.swift
//  SweatMates
//

import SwiftUI

struct SetupGroupView: View {
    @StateObject private var dataManager = DataManager.shared
    @State private var groupName = ""
    @State private var selectedResetDay: WeekResetDay = .sunday
    @State private var selectedWagerType: WagerType = .dinner
    @State private var customWager = ""
    @State private var moneyAmount = 5.0
    @State private var showHome = false

    var isCouple: Bool {
        dataManager.members.count == 2
    }

    var availableWagers: [WagerType] {
        if isCouple {
            return WagerType.allCases
        } else {
            return WagerType.allCases.filter { $0 != .romanticFavor }
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 30) {
                    Text("final setup")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.top, 60)

                    // Group name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("group name")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        TextField("", text: $groupName, prompt: Text(isCouple ? "couple goals 💕" : "the squad").foregroundColor(.white.opacity(0.5)))
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .textInputAutocapitalization(.words)
                    }
                    .padding(.horizontal, 40)

                    // Week reset day
                    VStack(alignment: .leading, spacing: 12) {
                        Text("when does the week reset?")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        HStack(spacing: 12) {
                            ForEach(WeekResetDay.allCases, id: \.self) { day in
                                Button {
                                    selectedResetDay = day
                                } label: {
                                    Text(day.rawValue)
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(selectedResetDay == day ? Color(hex: "667eea") : .white)
                                        .padding(.vertical, 12)
                                        .frame(maxWidth: .infinity)
                                        .background(selectedResetDay == day ? Color.white : Color.white.opacity(0.2))
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 40)

                    // Wager selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("what's the wager for losers?")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))

                        Text("whoever has the least workouts by end of week")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                            ForEach(availableWagers, id: \.self) { wager in
                                Button {
                                    selectedWagerType = wager
                                } label: {
                                    VStack(spacing: 8) {
                                        Text(wager.emoji)
                                            .font(.system(size: 32))
                                        Text(wager.rawValue.replacingOccurrences(of: wager.emoji, with: ""))
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(selectedWagerType == wager ? Color(hex: "667eea") : .white)
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(selectedWagerType == wager ? Color.white : Color.white.opacity(0.2))
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 40)

                    // Custom wager input
                    if selectedWagerType == .custom {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("describe the wager")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.9))

                            TextField("", text: $customWager, prompt: Text("loser has to...").foregroundColor(.white.opacity(0.5)))
                                .font(.system(size: 18, weight: .medium, design: .rounded))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 40)
                    }

                    // Money amount input
                    if selectedWagerType == .money {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("how much?")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.9))

                            HStack {
                                Text("$")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                TextField("", value: $moneyAmount, format: .number)
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .keyboardType(.numberPad)
                            }
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 40)
                    }

                    Spacer()

                    // Create group button
                    Button {
                        createGroup()
                    } label: {
                        Text("let's go! 🚀")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "667eea"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(canCreateGroup ? Color.white : Color.white.opacity(0.5))
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
                    }
                    .disabled(!canCreateGroup)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showHome) {
            HomeView()
        }
    }

    var canCreateGroup: Bool {
        if groupName.isEmpty { return false }
        if selectedWagerType == .custom && customWager.isEmpty { return false }
        return true
    }

    private func createGroup() {
        let memberIDs = dataManager.members.map { $0.id }

        let wager: Wager
        if selectedWagerType == .custom {
            wager = Wager(type: .custom, customDescription: customWager)
        } else if selectedWagerType == .money {
            wager = Wager(type: .money, moneyAmount: moneyAmount)
        } else {
            wager = Wager(type: selectedWagerType)
        }

        dataManager.createGroup(
            name: groupName,
            memberIDs: memberIDs,
            weekResetDay: selectedResetDay,
            wager: wager
        )

        showHome = true
    }
}

#Preview {
    SetupGroupView()
}
