//
//  MotApp.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

@main
struct MotApp: App {
    @StateObject private var tabBarState = TabBarState()
    @StateObject private var appStorage = AppStorageManager.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if appStorage.isUser {
                    TabBarView()
                        .environmentObject(tabBarState)
                        .transition(.opacity)
                } else {
                    LoginView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: appStorage.isUser)
        }
    }
}
