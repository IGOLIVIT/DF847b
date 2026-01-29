//
//  Reward.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import Foundation

enum RewardType: String, Codable {
    case prismEcho
    case glyphCard
    case gateKey
}

struct Reward: Identifiable, Codable {
    let id: UUID
    let type: RewardType
    let amount: Int
    
    init(type: RewardType, amount: Int = 1) {
        self.id = UUID()
        self.type = type
        self.amount = amount
    }
}
