//
//  NeonCard.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct NeonCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("CardSurface"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color("PrimaryAccent").opacity(0.3),
                                        Color("SecondaryAccent").opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color("PrimaryAccent").opacity(0.2), radius: 10, x: 0, y: 5)
            )
    }
}
