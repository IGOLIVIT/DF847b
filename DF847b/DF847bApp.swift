//
//  DF847bApp.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

@main
struct DF847bApp: App {
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false
    
    var body: some Scene {
        WindowGroup {
            if onboardingCompleted {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
    }
}
