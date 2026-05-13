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
                    Task {
                        await store.loadData()
                    }
                }
            }
        }
    }
}
