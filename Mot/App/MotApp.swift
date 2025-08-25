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
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var appStorage = AppStorageManager.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if appStorage.isUser {
                    TabBarView()
                        .transition(.opacity)
                        .onChange(of: scenePhase) { newPhase in
                            switch newPhase {
                            case .active:
                                NetworkMoniteringService.shared.startMonitoring()
                            case .background:
                                NetworkMoniteringService.shared.stopMonitoring()
                            case .inactive:
                                break
                            @unknown default:
                                break
                          }
                      }
                } else {
                    LoginView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: appStorage.isUser)
        }
    }
}
