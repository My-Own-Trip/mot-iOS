//
//  MotApp.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

@main
struct MotApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var tabBarState = TabBarState()
    
    var body: some Scene {
        WindowGroup {
            TabBarView()
                .environmentObject(tabBarState)
        }
    }
}
