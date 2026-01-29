//
//  World.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Foundation

struct World: Identifiable, Codable {
    let id: Int
    let name: String
    let description: String
    let lore: String
    let theme: WorldTheme
    let unlockRequirement: Int // Level ID required to unlock
    
    static let allWorlds: [World] = [
        World(
            id: 1,
            name: "Neon Atrium",
            description: "Where light first bends and gravity learns your name.",
            lore: "In the beginning, there was only light. Prism Pin emerged from the first refraction, a tiny traveler in a garden of pure energy. The Atrium teaches the fundamentals: every bounce matters, every angle tells a story.",
            theme: .neonAtrium,
            unlockRequirement: 0
        ),
        World(
            id: 2,
            name: "Violet Reef",
            description: "Currents flow and pegs drift like thoughts in deep water.",
            lore: "Beyond the Atrium lies the Reef, where physics itself becomes fluid. Here, pegs drift with invisible currents, and Prism Pin must learn to read the flow. The waters remember every successful passage.",
            theme: .violetReef,
            unlockRequirement: 12
        ),
        World(
            id: 3,
            name: "Sky Circuit",
            description: "Where gravity pulses and time itself shifts.",
            lore: "The highest realm, where the laws of motion bend to cosmic rhythms. Gravity itself pulses here, and pads shift with the heartbeat of the universe. Only masters of the first two worlds may enter.",
            theme: .skyCircuit,
            unlockRequirement: 24
        )
    ]
    
    static func world(id: Int) -> World? {
        return allWorlds.first { $0.id == id }
    }
}
