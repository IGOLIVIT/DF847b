//
//  GlowButton.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct GlowButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyle = .primary
    
    enum ButtonStyle {
        case primary
        case secondary
        case danger
    }
    
    var body: some View {
        Button(action: {
            Haptics.medium()
            action()
        }) {
            Text(title)
                .font(.headline)
                .foregroundColor(style == .primary ? Color("TextPrimary") : Color("TextSecondary"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(backgroundColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderColor, lineWidth: 2)
                        )
                        .shadow(color: shadowColor, radius: 8, x: 0, y: 4)
                )
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return Color("PrimaryAccent").opacity(0.2)
        case .secondary:
            return Color("CardSurface")
        case .danger:
            return Color("Danger").opacity(0.2)
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .primary:
            return Color("PrimaryAccent")
        case .secondary:
            return Color("SecondaryAccent")
        case .danger:
            return Color("Danger")
        }
    }
    
    private var shadowColor: Color {
        switch style {
        case .primary:
            return Color("PrimaryAccent").opacity(0.4)
        case .secondary:
            return Color("SecondaryAccent").opacity(0.3)
        case .danger:
            return Color("Danger").opacity(0.3)
        }
    }
}
