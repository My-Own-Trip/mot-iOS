//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @StateObject private var coord = AppCoordinator.shared
    @StateObject private var store: TabBarStore = TabBarStore()
    @StateObject private var networkMonitor = NetworkMoniteringService.shared
    
    init() {
        let appearance = UINavigationBarAppearance()
        
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .gray15
        appearance.titleTextAttributes = [.foregroundColor: UIColor(Color.rosyPink)]
        appearance.shadowColor = .clear
        
        // 전체 appearance에 적용
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        
        // 새로고침 spinner 컬러 변경
        UIRefreshControl.appearance().tintColor = .rosyPink
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch coord.selectedTab {
                case .home:
                    NavigationStack {
                        HomeView()
                    }
                    .tint(.rosyPink)
                    .toolbar(.hidden, for: .tabBar)
                    
                case .community:
                    NavigationStack {
                        CommunityView()
                    }
                    .tint(.rosyPink)
                    
                case .chat:
                    NavigationStack(path: $coord.chatTabPath) {
                        ChatRoomListView()
                            .navigationDestination(for: ChatTabPathItem.self) { item in
                                ChatRoomView(roomID: item.roomId, partnerNick: item.nick)
                            }
                    }
                    .tint(.rosyPink)
                    
                case .profile:
                    NavigationStack {
                        ProfileView()
                    }
                    .tint(.rosyPink)
                }
            }
            .environmentObject(coord)
            .environmentObject(store)
            
            CustomTabBar(selectedTab: $coord.selectedTab)
                .opacity(store.state.isHidden ? 0.0 : 1.0)
            
            ToastMessageView(store.state.toastMessage)
                .opacity(store.state.isShowingToastMessage ? 1.0 : 0.0)
                .offset(y: store.state.isShowingToastMessage ?
                        (store.state.isHidden ? -20 : -100) :
                            (store.state.isHidden ? 20 : -50)
                    )
                .animation(.spring(duration: 0.5), value: store.state.isShowingToastMessage)
                .onChange(of: networkMonitor.isConnected) { isConnected in
                    if !isConnected {
                        store.send(.becomeVisibleToastMessage)
                    }
                }
        }
    }
}
