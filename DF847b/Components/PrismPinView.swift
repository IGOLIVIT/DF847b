//
//  PrismPinView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct PrismPinView: View {
    var size: CGFloat = 40
    @State private var glowPulse: Bool = false
    
    var body: some View {
        ZStack {
            // Outer glow
            Triangle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color("PrimaryAccent").opacity(0.6),
                            Color("SecondaryAccent").opacity(0.3),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.3,
                        endRadius: size * 0.8
                    )
                )
                .frame(width: size * 1.5, height: size * 1.5)
                .opacity(glowPulse ? 0.8 : 0.5)
            
            // Main triangle
            Triangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color("PrimaryAccent"),
                            Color("SecondaryAccent"),
                            Color("PrimaryAccent")
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Triangle()
                        .stroke(Color("TextPrimary").opacity(0.3), lineWidth: 1)
                )
            
            // Eyes
            HStack(spacing: size * 0.15) {
                Circle()
                    .fill(Color("TextPrimary"))
                    .frame(width: size * 0.15, height: size * 0.15)
                Circle()
                    .fill(Color("TextPrimary"))
                    .frame(width: size * 0.15, height: size * 0.15)
            }
            .offset(y: -size * 0.15)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                glowPulse.toggle()
            }
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
