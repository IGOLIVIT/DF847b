//
//  MainTabView.swift
//  DF847b
//
//  Created by IGOR on 28/01/2026.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var progressViewModel = ProgressViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            PlayView(progressViewModel: progressViewModel)
                .tabItem {
                    Label("Play", systemImage: "play.circle.fill")
                }
                .tag(0)
            
            WorldsView(progressViewModel: progressViewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Worlds", systemImage: "globe")
                }
                .tag(1)
            
            SettingsView(progressViewModel: progressViewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .accentColor(Color("PrimaryAccent"))
    }
}
