//
//  LevelDefinition.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Foundation

enum PadType: String, Codable {
    case gate
    case boost
    case stabilize
    case wild
}

enum WorldTheme: String, Codable {
    case neonAtrium
    case violetReef
    case skyCircuit
}

struct LevelDefinition: Identifiable, Codable {
    let id: Int
    let worldId: Int
    let levelNumber: Int
    let targetPadType: PadType
    let minimumScore: Int
    let attemptsAllowed: Int // Based on difficulty multiplier
    let worldTheme: WorldTheme
    let hasDriftingPegs: Bool
    let hasCurrentZones: Bool
    let hasGravityPulse: Bool
    
    static let allLevels: [LevelDefinition] = {
        var levels: [LevelDefinition] = []
        
        // World 1: Neon Atrium (Levels 1-12)
        for i in 1...12 {
            levels.append(LevelDefinition(
                id: i,
                worldId: 1,
                levelNumber: i,
                targetPadType: i <= 4 ? .gate : (i <= 8 ? .boost : .stabilize),
                minimumScore: 100 + (i * 50),
                attemptsAllowed: 5,
                worldTheme: .neonAtrium,
                hasDriftingPegs: false,
                hasCurrentZones: false,
                hasGravityPulse: false
            ))
        }
        
        // World 2: Violet Reef (Levels 13-24)
        for i in 13...24 {
            let localLevel = i - 12
            levels.append(LevelDefinition(
                id: i,
                worldId: 2,
                levelNumber: localLevel,
                targetPadType: localLevel <= 4 ? .gate : (localLevel <= 8 ? .boost : .wild),
                minimumScore: 700 + ((i - 12) * 75),
                attemptsAllowed: 4,
                worldTheme: .violetReef,
                hasDriftingPegs: true,
                hasCurrentZones: true,
                hasGravityPulse: false
            ))
        }
        
        // World 3: Sky Circuit (Levels 25-36)
        for i in 25...36 {
            let localLevel = i - 24
            levels.append(LevelDefinition(
                id: i,
                worldId: 3,
                levelNumber: localLevel,
                targetPadType: localLevel <= 4 ? .gate : (localLevel <= 8 ? .stabilize : .wild),
                minimumScore: 1600 + ((i - 24) * 100),
                attemptsAllowed: 3,
                worldTheme: .skyCircuit,
                hasDriftingPegs: true,
                hasCurrentZones: true,
                hasGravityPulse: true
            ))
        }
        
        return levels
    }()
    
    static func level(id: Int) -> LevelDefinition? {
        return allLevels.first { $0.id == id }
    }
}
