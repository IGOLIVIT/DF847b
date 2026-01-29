//
//  PlayView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct PlayView: View {
    @ObservedObject var progressViewModel: ProgressViewModel
    @StateObject private var gameViewModel: GameViewModel
    @State private var showGame = false
    @State private var showTutorial = false
    @State private var dailyChallengeTimeRemaining = ""
    
    init(progressViewModel: ProgressViewModel) {
        self.progressViewModel = progressViewModel
        _gameViewModel = StateObject(wrappedValue: GameViewModel(progressViewModel: progressViewModel))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Current Status Card
                        NeonCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Current Journey")
                                    .font(.headline)
                                    .foregroundColor(Color("TextPrimary"))
                                
                                if let world = progressViewModel.getCurrentWorld(),
                                   let level = progressViewModel.getCurrentLevel() {
                                    Text("\(world.name) • Level \(level.levelNumber)")
                                        .font(.subheadline)
                                        .foregroundColor(Color("TextSecondary"))
                                    
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text("Best Score")
                                                .font(.caption)
                                                .foregroundColor(Color("TextSecondary"))
                                            Text("\(progressViewModel.getBestScore(for: level.id))")
                                                .font(.title3)
                                                .foregroundColor(Color("PrimaryAccent"))
                                        }
                                        
                                        Spacer()
                                        
                                        VStack(alignment: .trailing) {
                                            Text("Streak")
                                                .font(.caption)
                                                .foregroundColor(Color("TextSecondary"))
                                            Text("\(progressViewModel.progress.currentStreak)")
                                                .font(.title3)
                                                .foregroundColor(Color("Success"))
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        // Start Run Card
                        NeonCard {
                            VStack(spacing: 20) {
                                Text("Start Run")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("TextPrimary"))
                                
                                // Difficulty Selector
                                Picker("Difficulty", selection: $gameViewModel.selectedDifficulty) {
                                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                        Text(difficulty.rawValue).tag(difficulty)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .padding(.horizontal)
                                
                                GlowButton(title: "Launch", action: {
                                    gameViewModel.loadCurrentLevel()
                                    showGame = true
                                })
                            }
                        }
                        .padding(.horizontal)
                        
                        // Daily Challenge Card
                        NeonCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Gate of the Day")
                                        .font(.headline)
                                        .foregroundColor(Color("TextPrimary"))
                                    Spacer()
                                    Text(dailyChallengeTimeRemaining)
                                        .font(.caption)
                                        .foregroundColor(Color("TextSecondary"))
                                }
                                
                                Text("Complete today's special challenge for bonus rewards")
                                    .font(.subheadline)
                                    .foregroundColor(Color("TextSecondary"))
                                
                                GlowButton(title: "Challenge", action: {
                                    gameViewModel.loadCurrentLevel()
                                    showGame = true
                                }, style: .secondary)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Tutorial Button
                        Button(action: {
                            showTutorial = true
                        }) {
                            HStack {
                                Image(systemName: "questionmark.circle")
                                Text("How to Play")
                            }
                            .font(.subheadline)
                            .foregroundColor(Color("TextSecondary"))
                            .padding()
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Play")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showGame) {
                GameView(gameViewModel: gameViewModel, progressViewModel: progressViewModel)
            }
            .sheet(isPresented: $showTutorial) {
                TutorialView()
            }
            .onAppear {
                updateDailyChallengeTimer()
                Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    updateDailyChallengeTimer()
                }
            }
        }
    }
    
    private func updateDailyChallengeTimer() {
        let calendar = Calendar.current
        let now = Date()
        let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now)!)
        let timeRemaining = tomorrow.timeIntervalSince(now)
        
        let hours = Int(timeRemaining) / 3600
        let minutes = Int(timeRemaining) / 60 % 60
        
        dailyChallengeTimeRemaining = "\(hours)h \(minutes)m"
    }
}

struct TutorialView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        TutorialSection(
                            title: "Launch Control",
                            description: "Adjust the angle slider before launching. The angle determines your initial trajectory through the peg garden."
                        )
                        
                        TutorialSection(
                            title: "Air Steering",
                            description: "After launching, you have 3 nudges to slightly adjust your path left or right. Use them wisely!"
                        )
                        
                        TutorialSection(
                            title: "Pegs & Scoring",
                            description: "Bounce off pegs to build your score. Cyan pegs multiply points. Magenta pegs extend combos. Gold pegs drop rare rewards."
                        )
                        
                        TutorialSection(
                            title: "Landing Pads",
                            description: "Each level has a target pad type. Land on the correct pad to complete the level. Different pads have different properties."
                        )
                    }
                    .padding()
                }
            }
            .navigationTitle("How to Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color("PrimaryAccent"))
                }
            }
        }
    }
}

struct TutorialSection: View {
    let title: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            Text(description)
                .font(.body)
                .foregroundColor(Color("TextSecondary"))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("CardSurface").opacity(0.5))
        )
    }
}
