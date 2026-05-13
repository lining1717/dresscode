//
//  ContentView.swift
//  dresscode
//
//  Created by eleme on 2026/5/13.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = AppDataStore.shared
    @State private var selectedTab: Tab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("首页", systemImage: selectedTab == .home ? "house.fill" : "house")
                }
                .tag(Tab.home)

            WardrobeView()
                .tabItem {
                    Label("衣柜", systemImage: selectedTab == .wardrobe ? "tshirt.fill" : "tshirt")
                }
                .tag(Tab.wardrobe)

            OutfitLogView()
                .tabItem {
                    Label("记录", systemImage: selectedTab == .records ? "calendar.badge.clock" : "calendar")
                }
                .tag(Tab.records)

            ProfileView()
                .tabItem {
                    Label("我的", systemImage: selectedTab == .profile ? "person.fill" : "person")
                }
                .tag(Tab.profile)
        }
        .tint(.accentColor)
    }
}

enum Tab: Hashable {
    case home, wardrobe, records, profile
}

#Preview {
    ContentView()
}
