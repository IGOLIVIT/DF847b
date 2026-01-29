//
//  SettingsView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progressViewModel: ProgressViewModel
    @State private var showResetConfirmation = false
    @State private var showScoringInfo = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Stats Section
                        NeonCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Statistics")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color("TextPrimary"))
                                
                                StatRow(label: "Total Runs", value: "\(progressViewModel.progress.totalRuns)")
                                StatRow(label: "Total Wins", value: "\(progressViewModel.progress.totalWins)")
                                StatRow(label: "Best Streak", value: "\(progressViewModel.progress.bestStreak)")
                                StatRow(label: "Prism Echoes", value: "\(progressViewModel.progress.totalPrismEchoes)")
                                StatRow(label: "Glyph Cards", value: "\(progressViewModel.progress.glyphCardsCollected)")
                                StatRow(label: "Play Time", value: formatPlayTime(progressViewModel.progress.totalPlayTime))
                            }
                        }
                        .padding(.horizontal)
                        
                        // Actions Section
                        VStack(spacing: 16) {
                            GlowButton(title: "How Scoring Works", action: {
                                showScoringInfo = true
                            }, style: .secondary)
                            
                            GlowButton(title: "Reset Progress", action: {
                                showResetConfirmation = true
                            }, style: .danger)
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Reset Progress", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    progressViewModel.resetProgress()
                    Haptics.heavy()
                }
            } message: {
                Text("This will permanently delete all your progress, scores, and collected rewards. This action cannot be undone.")
            }
            .sheet(isPresented: $showScoringInfo) {
                ScoringInfoView()
            }
        }
    }
    
    private func formatPlayTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) / 60 % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.body)
                .foregroundColor(Color("TextSecondary"))
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(Color("TextPrimary"))
        }
    }
}

struct ScoringInfoView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        ScoringSection(
                            title: "Base Scoring",
                            description: "Each peg bounce adds 10 points multiplied by your current multiplier."
                        )
                        
                        ScoringSection(
                            title: "Cyan Pegs",
                            description: "Increase your multiplier by 1 (max 5x) and add 20 points."
                        )
                        
                        ScoringSection(
                            title: "Magenta Pegs",
                            description: "Extend your combo and add bonus points based on combo count."
                        )
                        
                        ScoringSection(
                            title: "Gold Pegs",
                            description: "Rare pegs that add 50 points and drop Prism Echo rewards."
                        )
                        
                        ScoringSection(
                            title: "Landing Bonus",
                            description: "Landing on the target pad adds bonus points based on bounce count."
                        )
                        
                        ScoringSection(
                            title: "Level Completion",
                            description: "You must reach the minimum score and land on the correct pad type to complete a level."
                        )
                    }
                    .padding()
                }
            }
            .navigationTitle("Scoring")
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

struct ScoringSection: View {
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
