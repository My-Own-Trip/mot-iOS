//
//  MotApp.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

@main
struct MotApp: App {
    @StateObject private var reloginState = ReloginState.shared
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
                                
                                if let firstOrder = MyOrderRepository.shared.loadAllOrders().first {
                                    if firstOrder.canStartLiveActivity {
                                        ActivityReservationManager.shared.startActivity(for: firstOrder)
                                    }
                                }
                            case .background:
                                NetworkMoniteringService.shared.stopMonitoring()
                            case .inactive:
                                break
                            @unknown default:
                                break
                            }
                        }
                        .alert("세션 만료", isPresented: $reloginState.showLoginAlert) {
                            Button {
                                // 로그아웃 처리 + 저장된 데이터 삭제
                                appStorage.isUser = false
                                AppStorageManager.shared.clearAllAppStorage()
                            } label: {
                                Text("로그아웃")
                            }
                        } message: {
                            Text("세션이 만료되었습니다\n 다시 로그인해주세요")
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
