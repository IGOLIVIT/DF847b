//
//  OnboardingView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            
            TabView(selection: $currentPage) {
                OnboardingPage(
                    title: "Meet Prism Pin.",
                    subtitle: "A tiny crystal traveler guided by gravity and light.",
                    pageIndex: 0
                )
                .tag(0)
                
                OnboardingPage(
                    title: "Bounce through the peg gardens.",
                    subtitle: "Aim your launch. Control your angle. Chain reactions matter.",
                    pageIndex: 1
                )
                .tag(1)
                
                OnboardingPage(
                    title: "Unlock worlds and master gates.",
                    subtitle: "Each gate has rules. Each world changes physics.",
                    pageIndex: 2,
                    showContinue: true,
                    onContinue: {
                        onboardingCompleted = true
                    }
                )
                .tag(2)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let subtitle: String
    let pageIndex: Int
    var showContinue: Bool = false
    var onContinue: (() -> Void)? = nil
    
    @State private var floatOffset: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Floating Prism Pin
            PrismPinView(size: 80)
                .offset(y: floatOffset)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                        floatOffset = -20
                    }
                }
            
            VStack(spacing: 16) {
                Text(title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color("TextPrimary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Text(subtitle)
                    .font(.title3)
                    .foregroundColor(Color("TextSecondary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            if showContinue {
                GlowButton(title: "Continue", action: {
                    onContinue?()
                })
                .padding(.horizontal, 40)
                .padding(.top, 20)
            }
            
            Spacer()
        }
    }
}
