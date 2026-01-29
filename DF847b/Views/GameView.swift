//
//  GameView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct GameView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @ObservedObject var progressViewModel: ProgressViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            
            if let level = gameViewModel.currentLevel {
                VStack(spacing: 0) {
                    // HUD
                    GameHUD(gameViewModel: gameViewModel, level: level)
                        .padding()
                    
                    // Game Board
                    GeometryReader { geometry in
                        PegBoardView(
                            level: level,
                            onPegHit: { pegType in
                                gameViewModel.handlePegHit(pegType: pegType)
                            },
                            onPadLanding: { padType in
                                gameViewModel.handlePadLanding(padType: padType)
                            },
                            isGameActive: $gameViewModel.isGameActive,
                            launchAngle: $gameViewModel.launchAngle,
                            getNudgeImpulseX: { gameViewModel.nudgeImpulseX },
                            clearNudgeImpulse: { gameViewModel.clearNudgeImpulse() }
                        )
                    }
                    
                    // Controls
                    if !gameViewModel.isGameActive && !gameViewModel.isGameComplete && !gameViewModel.isGameFailed {
                        LaunchControls(gameViewModel: gameViewModel) {
                            // Launch action handled in LaunchControls
                        }
                        .padding()
                    } else if gameViewModel.isGameActive {
                        InGameControls(gameViewModel: gameViewModel)
                            .padding()
                    }
                }
            }
            
            // Win/Lose Overlays
            if gameViewModel.isGameComplete {
                LevelCompleteOverlay(
                    gameViewModel: gameViewModel,
                    onNext: {
                        gameViewModel.nextLevel()
                    },
                    onRetry: {
                        gameViewModel.retryAttempt()
                    },
                    onBack: {
                        gameViewModel.backToMenu()
                        dismiss()
                    }
                )
            }
            
            if gameViewModel.isGameFailed && !gameViewModel.isGameActive {
                LevelFailedOverlay(
                    gameViewModel: gameViewModel,
                    onRetry: {
                        gameViewModel.retryAttempt()
                    },
                    onBack: {
                        gameViewModel.backToMenu()
                        dismiss()
                    }
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Back") {
                    gameViewModel.backToMenu()
                    dismiss()
                }
                .foregroundColor(Color("TextPrimary"))
            }
        }
    }
}

struct GameHUD: View {
    @ObservedObject var gameViewModel: GameViewModel
    let level: LevelDefinition
    
    private var targetPadLabel: String {
        switch level.targetPadType {
        case .gate: return "Gate"
        case .boost: return "Boost"
        case .stabilize: return "Stable"
        case .wild: return "Wild"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Level \(level.levelNumber)")
                        .font(.headline)
                        .foregroundColor(Color("TextPrimary"))
                    Text("Attempts: \(gameViewModel.attemptsRemaining)")
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Score: \(gameViewModel.currentScore)")
                        .font(.headline)
                        .foregroundColor(Color("PrimaryAccent"))
                    Text("Min: \(level.minimumScore)")
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
            (Text("Land on: ") + Text(targetPadLabel).fontWeight(.bold).foregroundColor(Color("Success")) + Text(" to win"))
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("CardSurface").opacity(0.8))
        )
    }
}

struct LaunchControls: View {
    @ObservedObject var gameViewModel: GameViewModel
    let onLaunch: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("Launch Angle")
                    .font(.subheadline)
                    .foregroundColor(Color("TextSecondary"))
                
                Slider(value: $gameViewModel.launchAngle, in: -45...45)
                    .tint(Color("PrimaryAccent"))
                
                Text("\(Int(gameViewModel.launchAngle))°")
                    .font(.caption)
                    .foregroundColor(Color("TextPrimary"))
            }
            
            GlowButton(title: "Launch", action: {
                gameViewModel.startGame()
                onLaunch()
            })
        }
    }
}

struct InGameControls: View {
    @ObservedObject var gameViewModel: GameViewModel
    
    var body: some View {
        HStack(spacing: 20) {
            Button(action: {
                gameViewModel.useNudge(direction: .left)
            }) {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.title)
                    .foregroundColor(
                        gameViewModel.nudgesRemaining > 0
                        ? Color("SecondaryAccent")
                        : Color("TextSecondary").opacity(0.3)
                    )
            }
            .disabled(gameViewModel.nudgesRemaining == 0)
            
            Text("Nudges: \(gameViewModel.nudgesRemaining)")
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
            
            Button(action: {
                gameViewModel.useNudge(direction: .right)
            }) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title)
                    .foregroundColor(
                        gameViewModel.nudgesRemaining > 0
                        ? Color("SecondaryAccent")
                        : Color("TextSecondary").opacity(0.3)
                    )
            }
            .disabled(gameViewModel.nudgesRemaining == 0)
        }
    }
}

struct LevelCompleteOverlay: View {
    @ObservedObject var gameViewModel: GameViewModel
    let onNext: () -> Void
    let onRetry: () -> Void
    let onBack: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            NeonCard {
                VStack(spacing: 24) {
                    Text("Level Complete!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color("Success"))
                    
                    Text("Score: \(gameViewModel.currentScore)")
                        .font(.title2)
                        .foregroundColor(Color("TextPrimary"))
                    
                    if !gameViewModel.earnedRewards.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Rewards Earned:")
                                .font(.headline)
                                .foregroundColor(Color("TextPrimary"))
                            
                            ForEach(gameViewModel.earnedRewards) { reward in
                                HStack {
                                    Text(rewardTypeLabel(reward.type))
                                    Spacer()
                                    Text("x\(reward.amount)")
                                }
                                .foregroundColor(Color("TextSecondary"))
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("CardSurface").opacity(0.5))
                        )
                    }
                    
                    HStack(spacing: 12) {
                        GlowButton(title: "Next", action: onNext)
                        GlowButton(title: "Retry", action: onRetry, style: .secondary)
                    }
                    
                    GlowButton(title: "Back to Menu", action: onBack, style: .secondary)
                }
            }
            .padding()
        }
    }
    
    private func rewardTypeLabel(_ type: RewardType) -> String {
        switch type {
        case .prismEcho:
            return "Prism Echo"
        case .glyphCard:
            return "Glyph Card"
        case .gateKey:
            return "Gate Key"
        }
    }
}

struct LevelFailedOverlay: View {
    @ObservedObject var gameViewModel: GameViewModel
    let onRetry: () -> Void
    let onBack: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            NeonCard {
                VStack(spacing: 24) {
                    Text("Attempt Failed")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color("Danger"))
                    
                    Text("Attempts Remaining: \(gameViewModel.attemptsRemaining)")
                        .font(.body)
                        .foregroundColor(Color("TextSecondary"))
                    
                    HStack(spacing: 12) {
                        if gameViewModel.attemptsRemaining > 0 {
                            GlowButton(title: "Retry", action: onRetry)
                        }
                        GlowButton(title: "Back to Menu", action: onBack, style: .secondary)
                    }
                }
            }
            .padding()
        }
    }
}
