//
//  UserDefaultsStore.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Foundation

class UserDefaultsStore {
    private static let progressKey = "gameProgress"
    private static let onboardingCompletedKey = "onboardingCompleted"
    private static let playTimeStartKey = "playTimeStart"
    
    static func saveProgress(_ progress: GameProgress) {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
    
    static func loadProgress() -> GameProgress {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let progress = try? JSONDecoder().decode(GameProgress.self, from: data) {
            return progress
        }
        return GameProgress()
    }
    
    static var isOnboardingCompleted: Bool {
        get {
            UserDefaults.standard.bool(forKey: onboardingCompletedKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: onboardingCompletedKey)
        }
    }
    
    static func startPlayTimeTracking() {
        UserDefaults.standard.set(Date(), forKey: playTimeStartKey)
    }
    
    static func updatePlayTime() {
        guard let startDate = UserDefaults.standard.object(forKey: playTimeStartKey) as? Date else {
            startPlayTimeTracking()
            return
        }
        
        let elapsed = Date().timeIntervalSince(startDate)
        var progress = loadProgress()
        progress.totalPlayTime += elapsed
        saveProgress(progress)
        startPlayTimeTracking()
    }
}
