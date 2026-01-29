//
//  PegBoardView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct PegBoardView: View {
    let level: LevelDefinition
    let onPegHit: (PegType) -> Void
    let onPadLanding: (PadType) -> Void
    @Binding var isGameActive: Bool
    @Binding var launchAngle: Double
    /// Текущий импульс нуджа (читается физикой каждый кадр; сброс через clearNudge)
    let getNudgeImpulseX: () -> CGFloat
    let clearNudgeImpulse: () -> Void
    @State private var prismPosition: CGPoint = CGPoint(x: 0, y: 0)
    @State private var isFalling: Bool = false
    @State private var velocity: CGPoint = .zero
    @State private var hitPegs: Set<Int> = []
    @State private var gameTimer: Timer?
    
    private let rows = 8
    private let cols = 6
    private let pegSpacing: CGFloat = 50
    private let boardPadding: CGFloat = 20
    
    /// Ширина сетки пегов (от центра первого до центра последнего в самой широкой строке)
    private var pegBoardWidth: CGFloat {
        (CGFloat(cols - 1) * pegSpacing) + (pegSpacing / 2)
    }
    
    private func pegCenterX(col: Int, row: Int, width: CGFloat) -> CGFloat {
        let offsetX = (width - pegBoardWidth) / 2
        return offsetX + CGFloat(col) * pegSpacing + (row % 2 == 0 ? 0 : pegSpacing / 2)
    }
    
    private func pegCenterY(row: Int) -> CGFloat {
        CGFloat(row) * pegSpacing + boardPadding + 100
    }
    
    /// Высота зоны подушек внизу экрана
    private let padsZoneHeight: CGFloat = 80
    
    var body: some View {
        GeometryReader { geometry in
            let safeBottom = geometry.safeAreaInsets.bottom
            let padsY = geometry.size.height - padsZoneHeight - safeBottom
            
            ZStack(alignment: .top) {
                // Background based on world theme
                themeBackground
                    .ignoresSafeArea()
                
                // Pegs (только выше зоны подушек)
                ForEach(0..<(rows * cols), id: \.self) { index in
                    let row = index / cols
                    let col = index % cols
                    let x = pegCenterX(col: col, row: row, width: geometry.size.width)
                    let y = pegCenterY(row: row)
                    
                    if x >= 0 && x <= geometry.size.width && y < padsY - 20 {
                        PegView(
                            type: pegType(for: index),
                            isHit: hitPegs.contains(index)
                        )
                        .position(x: x, y: y)
                    }
                }
                
                // Prism Pin (над подушками)
                if isFalling {
                    PrismPinView(size: 20)
                        .position(prismPosition)
                }
            }
            .overlay(alignment: .bottom) {
                // Подушки внизу экрана, под игровым полем
                HStack(spacing: 16) {
                    ForEach([PadType.gate, .boost, .stabilize, .wild], id: \.self) { padType in
                        PadView(type: padType)
                            .frame(width: 64, height: 32)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.bottom, safeBottom > 0 ? safeBottom : 16)
                .background(Color("CardSurface").opacity(0.95))
            }
            .onChange(of: isGameActive) { newValue in
                if newValue && !isFalling {
                    launch(in: geometry)
                } else if !newValue {
                    stopGame()
                }
            }
            .onAppear {
                if isGameActive && !isFalling {
                    launch(in: geometry)
                }
            }
        }
    }
    
    private func stopGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        isFalling = false
        hitPegs.removeAll()
    }
    
    private var themeBackground: some View {
        Group {
            switch level.worldTheme {
            case .neonAtrium:
                LinearGradient(
                    colors: [
                        Color("AppBackground"),
                        Color("CardSurface").opacity(0.3)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            case .violetReef:
                LinearGradient(
                    colors: [
                        Color("CardSurface"),
                        Color("PrimaryAccent").opacity(0.2)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            case .skyCircuit:
                LinearGradient(
                    colors: [
                        Color("SecondaryAccent").opacity(0.1),
                        Color("AppBackground")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
    }
    
    private func pegType(for index: Int) -> PegType {
        let random = (index * 7 + 13) % 100
        if random < 5 {
            return .gold
        } else if random < 15 {
            return .cyan
        } else if random < 30 {
            return .magenta
        } else {
            return .normal
        }
    }
    
    private func launch(in geometry: GeometryProxy) {
        stopGame()
        isFalling = true
        hitPegs.removeAll()
        prismPosition = CGPoint(x: geometry.size.width / 2, y: 50)
        let radians = launchAngle * .pi / 180
        velocity = CGPoint(x: sin(radians) * 300, y: cos(radians) * 300)
        
        let width = geometry.size.width
        let safeBottom = geometry.safeAreaInsets.bottom
        // Приземление считаем только когда шар реально вошёл в зону подушек (нижняя половина зоны)
        let landingThresholdY = geometry.size.height - (padsZoneHeight / 2) - safeBottom
        
        // Simple physics simulation
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            if !self.isFalling || !self.isGameActive {
                timer.invalidate()
                self.gameTimer = nil
                return
            }
            
            // Применить нудж (стрелки) к скорости — читаем актуальное значение каждый кадр
            let impulse = self.getNudgeImpulseX()
            if impulse != 0 {
                self.velocity.x += impulse
                DispatchQueue.main.async {
                    self.clearNudgeImpulse()
                }
            }
            
            // Update position
            self.prismPosition.x += self.velocity.x * 0.016
            self.prismPosition.y += self.velocity.y * 0.016
            
            // Gravity
            self.velocity.y += 500 * 0.016
            
            // Check peg collisions
            self.checkPegCollisions(in: geometry)
            
            // Boundary checks
            if self.prismPosition.x < 0 || self.prismPosition.x > width {
                self.velocity.x *= -0.7
                self.prismPosition.x = max(0, min(width, self.prismPosition.x))
            }
            
            // Попадание в зону подушек — только когда шар в нижней части экрана (в зоне подушек)
            if self.prismPosition.y >= landingThresholdY {
                self.isFalling = false
                timer.invalidate()
                self.gameTimer = nil
                let pad = self.padAtPosition(x: self.prismPosition.x, width: width)
                DispatchQueue.main.async {
                    self.onPadLanding(pad)
                }
            }
        }
    }
    
    /// По координате X определяет, на какую подушку приземлился шар (4 равные полосы по ширине)
    private func padAtPosition(x: CGFloat, width: CGFloat) -> PadType {
        let pads: [PadType] = [.gate, .boost, .stabilize, .wild]
        let segmentWidth = width / CGFloat(pads.count)
        var index = Int(x / segmentWidth)
        if index < 0 { index = 0 }
        if index >= pads.count { index = pads.count - 1 }
        return pads[index]
    }
    
    private func checkPegCollisions(in geometry: GeometryProxy) {
        let width = geometry.size.width
        for index in 0..<(rows * cols) {
            if hitPegs.contains(index) { continue }
            
            let row = index / cols
            let col = index % cols
            let x = pegCenterX(col: col, row: row, width: width)
            let y = pegCenterY(row: row)
            
            let distance = sqrt(pow(prismPosition.x - x, 2) + pow(prismPosition.y - y, 2))
            
            if distance < 25 {
                hitPegs.insert(index)
                let pegType = pegType(for: index)
                onPegHit(pegType)
                
                // Bounce
                let dx = prismPosition.x - x
                let dy = prismPosition.y - y
                let normalLength = sqrt(dx * dx + dy * dy)
                if normalLength > 0 {
                    velocity.x = dx / normalLength * 200
                    velocity.y = dy / normalLength * 200
                }
            }
        }
    }
}

struct PegView: View {
    let type: PegType
    let isHit: Bool
    @State private var glow: Bool = false
    
    var body: some View {
        Circle()
            .fill(pegColor)
            .frame(width: 12, height: 12)
            .overlay(
                Circle()
                    .stroke(pegColor.opacity(0.5), lineWidth: 2)
            )
            .shadow(color: pegColor.opacity(isHit ? 0.8 : 0.3), radius: isHit ? 8 : 4)
            .scaleEffect(isHit ? 1.5 : 1.0)
            .animation(.spring(response: 0.3), value: isHit)
    }
    
    private var pegColor: Color {
        switch type {
        case .normal:
            return Color("TextSecondary")
        case .cyan:
            return Color("SecondaryAccent")
        case .magenta:
            return Color("PrimaryAccent")
        case .gold:
            return Color("GlowGold")
        }
    }
}

struct PadView: View {
    let type: PadType
    
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(padColor.opacity(0.3))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(padColor, lineWidth: 2)
            )
            .overlay(
                Text(padLabel)
                    .font(.caption2)
                    .foregroundColor(Color("TextPrimary"))
            )
    }
    
    private var padColor: Color {
        switch type {
        case .gate:
            return Color("Success")
        case .boost:
            return Color("SecondaryAccent")
        case .stabilize:
            return Color("PrimaryAccent")
        case .wild:
            return Color("GlowGold")
        }
    }
    
    private var padLabel: String {
        switch type {
        case .gate:
            return "Gate"
        case .boost:
            return "Boost"
        case .stabilize:
            return "Stable"
        case .wild:
            return "Wild"
        }
    }
}
