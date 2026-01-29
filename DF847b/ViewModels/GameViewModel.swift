//
//  GameViewModel.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Combine
import Foundation
import SwiftUI

enum Difficulty: String, CaseIterable {
    case calm = "Calm"
    case focus = "Focus"
    case chaos = "Chaos"
    
    var attemptsMultiplier: Double {
        switch self {
        case .calm: return 1.5
        case .focus: return 1.0
        case .chaos: return 0.7
        }
    }
}

class GameViewModel: ObservableObject {
    @Published var currentLevel: LevelDefinition?
    @Published var selectedDifficulty: Difficulty = .focus
    @Published var currentScore: Int = 0
    @Published var attemptsRemaining: Int = 0
    @Published var isGameActive: Bool = false
    @Published var isGameComplete: Bool = false
    @Published var isGameFailed: Bool = false
    @Published var earnedRewards: [Reward] = []
    @Published var launchAngle: Double = 0.0 // -45 to 45 degrees
    @Published var nudgesRemaining: Int = 3
    /// Импульс нуджа по X (применяется физикой в PegBoardView и сбрасывается)
    @Published var nudgeImpulseX: CGFloat = 0
    @Published var bounceCount: Int = 0
    @Published var multiplier: Int = 1
    @Published var comboCount: Int = 0
    
    private var progressViewModel: ProgressViewModel
    
    init(progressViewModel: ProgressViewModel) {
        self.progressViewModel = progressViewModel
        loadCurrentLevel()
    }
    
    func loadCurrentLevel() {
        currentLevel = progressViewModel.getCurrentLevel()
        if let level = currentLevel {
            attemptsRemaining = Int(Double(level.attemptsAllowed) * selectedDifficulty.attemptsMultiplier)
        }
    }
    
    func startGame() {
        guard let level = currentLevel else { return }
        isGameComplete = false
        isGameFailed = false
        currentScore = 0
        bounceCount = 0
        multiplier = 1
        comboCount = 0
        nudgesRemaining = 3
        earnedRewards = []
        if attemptsRemaining == 0 {
            attemptsRemaining = Int(Double(level.attemptsAllowed) * selectedDifficulty.attemptsMultiplier)
        }
        progressViewModel.progress.totalRuns += 1
        progressViewModel.save()
        UserDefaultsStore.startPlayTimeTracking()
        isGameActive = true
    }
    
    func handlePegHit(pegType: PegType) {
        bounceCount += 1
        Haptics.light()
        
        switch pegType {
        case .normal:
            currentScore += 10 * multiplier
        case .cyan:
            multiplier = min(multiplier + 1, 5)
            currentScore += 20 * multiplier
        case .magenta:
            comboCount += 1
            currentScore += 15 * multiplier * (1 + comboCount)
        case .gold:
            currentScore += 50 * multiplier
            // Prism Echo reward
            earnedRewards.append(Reward(type: .prismEcho, amount: 1))
        }
    }
    
    func handlePadLanding(padType: PadType) {
        guard let level = currentLevel, isGameActive else { return }
        
        let baseScore = currentScore + (bounceCount * 5)
        currentScore = baseScore
        
        isGameActive = false
        
        if padType == level.targetPadType && currentScore >= level.minimumScore {
            // Success!
            isGameComplete = true
            
            // Calculate rewards
            var rewards: [Reward] = []
            
            rewards.append(Reward(type: .prismEcho, amount: 1))
            
            if currentScore >= level.minimumScore * 2 {
                rewards.append(Reward(type: .glyphCard, amount: 1))
            }
            
            if level.levelNumber % 4 == 0 {
                rewards.append(Reward(type: .gateKey, amount: 1))
            }
            
            earnedRewards = rewards
            progressViewModel.completeLevel(level.id, score: currentScore, rewards: rewards)
            Haptics.success()
        } else {
            // Failed - wrong pad or insufficient score
            if attemptsRemaining <= 0 {
                failGame()
            } else {
                isGameFailed = true
                Haptics.medium()
            }
        }
    }
    
    func useNudge(direction: NudgeDirection) {
        guard nudgesRemaining > 0, isGameActive else { return }
        nudgesRemaining -= 1
        nudgeImpulseX = direction == .left ? -90 : 90
        Haptics.light()
    }
    
    func clearNudgeImpulse() {
        nudgeImpulseX = 0
    }
    
    func retryAttempt() {
        guard attemptsRemaining > 0 else {
            failGame()
            return
        }
        
        attemptsRemaining -= 1
        isGameActive = false
        isGameComplete = false
        isGameFailed = false
        launchAngle = 0.0
        nudgesRemaining = 3
        bounceCount = 0
        multiplier = 1
        comboCount = 0
        currentScore = 0
        earnedRewards = []
    }
    
    func failGame() {
        isGameActive = false
        isGameFailed = true
        progressViewModel.failLevel()
        UserDefaultsStore.updatePlayTime()
        Haptics.error()
    }
    
    func nextLevel() {
        loadCurrentLevel()
        isGameComplete = false
        isGameFailed = false
        UserDefaultsStore.updatePlayTime()
    }
    
    func backToMenu() {
        isGameActive = false
        isGameComplete = false
        isGameFailed = false
        UserDefaultsStore.updatePlayTime()
    }
}

enum PegType {
    case normal
    case cyan
    case magenta
    case gold
}

enum NudgeDirection {
    case left
    case right
}
