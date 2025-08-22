//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @EnvironmentObject private var tabBarState: TabBarState
    @StateObject private var networkMonitor = NetworkMoniteringService.shared
    @State private var isShowingToastMessage = false
    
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
    
    @State var selectedTab: TabItem = .home
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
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
                    NavigationStack {
                        ChatRoomListView()
                    }
                    .tint(.rosyPink)
                    
                case .profile:
                    NavigationStack {
                        ProfileView()
                    }
                    .tint(.rosyPink)
                }
                
            }
            
            CustomTabBar(selectedTab: $selectedTab)
                .opacity(tabBarState.isHidden ? 0.0 : 1.0)
            
            ToastMessageView(.networkDisconnect)
                .opacity(isShowingToastMessage ? 1.0 : 0.0)
                .offset(y: isShowingToastMessage ?
                        (tabBarState.isHidden ? -20 : -100) :
                        (tabBarState.isHidden ? 20 : -50)
                    )
                .animation(.spring(duration: 0.5), value: isShowingToastMessage)
                .onChange(of: networkMonitor.isConnected) { isConnected in
                    if !isConnected {
                        isShowingToastMessage = true
                        
                        Task {
                            try? await Task.sleep(nanoseconds: 2_000_000_000)
                            isShowingToastMessage = false
                        }
                    }
                }
        }
    }
}
