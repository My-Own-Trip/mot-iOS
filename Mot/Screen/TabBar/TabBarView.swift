//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @EnvironmentObject private var tabBarState: TabBarState
    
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
            
            if !tabBarState.isHidden {
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
    }
}
