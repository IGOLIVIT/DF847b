//
//  GameProgress.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Foundation

struct GameProgress: Codable {
    var currentLevel: Int
    var unlockedWorlds: Set<Int>
    var completedLevels: Set<Int>
    var bestScores: [Int: Int] // Level ID: Best Score
    var collectedRewards: [Reward]
    var totalPrismEchoes: Int
    var glyphCardsCollected: Int
    var gateKeysCollected: Int
    var currentStreak: Int
    var bestStreak: Int
    var totalRuns: Int
    var totalWins: Int
    var totalPlayTime: TimeInterval
    var lastPlayDate: Date?
    
    init() {
        self.currentLevel = 1
        self.unlockedWorlds = [1]
        self.completedLevels = []
        self.bestScores = [:]
        self.collectedRewards = []
        self.totalPrismEchoes = 0
        self.glyphCardsCollected = 0
        self.gateKeysCollected = 0
        self.currentStreak = 0
        self.bestStreak = 0
        self.totalRuns = 0
        self.totalWins = 0
        self.totalPlayTime = 0
        self.lastPlayDate = nil
    }
    
    mutating func completeLevel(_ levelId: Int, score: Int, rewards: [Reward]) {
        completedLevels.insert(levelId)
        
        if let currentBest = bestScores[levelId] {
            if score > currentBest {
                bestScores[levelId] = score
            }
        } else {
            bestScores[levelId] = score
        }
        
        collectedRewards.append(contentsOf: rewards)
        
        for reward in rewards {
            switch reward.type {
            case .prismEcho:
                totalPrismEchoes += reward.amount
            case .glyphCard:
                glyphCardsCollected += reward.amount
            case .gateKey:
                gateKeysCollected += reward.amount
            }
        }
        
        currentStreak += 1
        if currentStreak > bestStreak {
            bestStreak = currentStreak
        }
        
        totalWins += 1
        
        // Unlock next world if needed
        if levelId == 12 && !unlockedWorlds.contains(2) {
            unlockedWorlds.insert(2)
        }
        if levelId == 24 && !unlockedWorlds.contains(3) {
            unlockedWorlds.insert(3)
        }
        
        // Advance to next level
        if levelId < 36 {
            currentLevel = levelId + 1
        }
    }
    
    mutating func failLevel() {
        currentStreak = 0
    }
    
    mutating func reset() {
        self = GameProgress()
    }
}
