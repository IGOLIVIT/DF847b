//
//  WorldsView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct WorldsView: View {
    @ObservedObject var progressViewModel: ProgressViewModel
    @Binding var selectedTab: Int
    @State private var expandedLore: Int? = nil
    
    var body: some View {
        NavigationView {
            ZStack {
                AnimatedGradientBackground()
                
                ScrollView {
                    VStack(spacing: 24) {
                        ForEach(World.allWorlds) { world in
                            WorldCard(
                                world: world,
                                progressViewModel: progressViewModel,
                                isExpanded: expandedLore == world.id,
                                onExpandToggle: {
                                    withAnimation {
                                        expandedLore = expandedLore == world.id ? nil : world.id
                                    }
                                },
                                onEnter: {
                                    selectedTab = 0
                                }
                            )
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Worlds")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct WorldCard: View {
    let world: World
    @ObservedObject var progressViewModel: ProgressViewModel
    let isExpanded: Bool
    let onExpandToggle: () -> Void
    let onEnter: () -> Void
    
    private var isUnlocked: Bool {
        progressViewModel.isWorldUnlocked(world.id)
    }
    
    private var progress: Double {
        let worldLevels = LevelDefinition.allLevels.filter { $0.worldId == world.id }
        let completed = worldLevels.filter { progressViewModel.progress.completedLevels.contains($0.id) }.count
        return Double(completed) / Double(worldLevels.count)
    }
    
    private var glyphsCollected: Int {
        // Simplified: count based on completed levels
        let worldLevels = LevelDefinition.allLevels.filter { $0.worldId == world.id }
        return worldLevels.filter { progressViewModel.progress.completedLevels.contains($0.id) }.count
    }
    
    var body: some View {
        NeonCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(world.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color("TextPrimary"))
                        
                        Text(world.description)
                            .font(.subheadline)
                            .foregroundColor(Color("TextSecondary"))
                    }
                    
                    Spacer()
                    
                    if !isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.title)
                            .foregroundColor(Color("TextSecondary"))
                    }
                }
                
                // Progress Bar
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Progress")
                            .font(.caption)
                            .foregroundColor(Color("TextSecondary"))
                        Spacer()
                        Text("\(Int(progress * 100))%")
                            .font(.caption)
                            .foregroundColor(Color("TextSecondary"))
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color("CardSurface"))
                                .frame(height: 8)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [Color("PrimaryAccent"), Color("SecondaryAccent")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * progress, height: 8)
                                .animation(.spring(), value: progress)
                        }
                    }
                    .frame(height: 8)
                }
                
                HStack {
                    Text("Glyphs: \(glyphsCollected)")
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                    
                    Spacer()
                }
                
                // Lore Section
                if isExpanded {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Lore")
                            .font(.headline)
                            .foregroundColor(Color("TextPrimary"))
                        
                        Text(world.lore)
                            .font(.body)
                            .foregroundColor(Color("TextSecondary"))
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("AppBackground").opacity(0.5))
                    )
                    .transition(.opacity.combined(with: .scale))
                }
                
                // Action Button
                if isUnlocked {
                    Button(action: {
                        Haptics.medium()
                        onEnter()
                    }) {
                        Text("Enter")
                            .font(.headline)
                            .foregroundColor(Color("TextPrimary"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color("PrimaryAccent").opacity(0.3))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color("PrimaryAccent"), lineWidth: 1)
                                    )
                            )
                    }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Locked")
                            .font(.headline)
                            .foregroundColor(Color("TextSecondary"))
                        
                        Text("Complete level \(world.unlockRequirement) to unlock")
                            .font(.caption)
                            .foregroundColor(Color("TextSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("CardSurface").opacity(0.3))
                    )
                }
                
                // Lore Toggle
                Button(action: onExpandToggle) {
                    HStack {
                        Text(isExpanded ? "Hide Lore" : "Show Lore")
                            .font(.caption)
                            .foregroundColor(Color("SecondaryAccent"))
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption)
                            .foregroundColor(Color("SecondaryAccent"))
                    }
                }
            }
        }
    }
}
