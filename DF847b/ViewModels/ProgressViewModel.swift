//
//  ProgressViewModel.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Combine
import Foundation
import SwiftUI

class ProgressViewModel: ObservableObject {
    @Published var progress: GameProgress
    
    init() {
        self.progress = UserDefaultsStore.loadProgress()
    }
    
    func save() {
        UserDefaultsStore.saveProgress(progress)
    }
    
    func completeLevel(_ levelId: Int, score: Int, rewards: [Reward]) {
        progress.completeLevel(levelId, score: score, rewards: rewards)
        save()
    }
    
    func failLevel() {
        progress.failLevel()
        save()
    }
    
    func resetProgress() {
        progress.reset()
        save()
    }
    
    func getCurrentLevel() -> LevelDefinition? {
        return LevelDefinition.level(id: progress.currentLevel)
    }
    
    func getCurrentWorld() -> World? {
        guard let level = getCurrentLevel() else { return nil }
        return World.world(id: level.worldId)
    }
    
    func isWorldUnlocked(_ worldId: Int) -> Bool {
        return progress.unlockedWorlds.contains(worldId)
    }
    
    func getBestScore(for levelId: Int) -> Int {
        return progress.bestScores[levelId] ?? 0
    }
}
