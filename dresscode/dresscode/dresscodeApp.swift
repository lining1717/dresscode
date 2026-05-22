//
//  dresscodeApp.swift
//  dresscode
//
//  Created by eleme on 2026/5/13.
//

import SwiftUI

@main
struct dresscodeApp: App {
    @StateObject private var auth = AuthService.shared
    @StateObject private var store = AppDataStore.shared

    init() {
        // 清除 AsyncImage 缓存，确保加载最新图片（解决旧占位图缓存问题）
        URLCache.shared.removeAllCachedResponses()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isLoggedIn {
                    ContentView()
                } else {
                    LoginView()
                }
            }
            .onChange(of: auth.isLoggedIn) { _, loggedIn in
                if loggedIn {
                    URLCache.shared.removeAllCachedResponses()
                    Task {
                        await store.loadData()
                    }
                }
            }
        }
    }
}
