//
//  ChatApp.swift
//  ChatApp
//
//  Main application entry point
//

import SwiftUI

@main
struct ChatApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isAuthenticated {
                    MainTabView()
                } else {
                    AuthView()
                }
            }
            .environmentObject(authViewModel)
        }
    }
}