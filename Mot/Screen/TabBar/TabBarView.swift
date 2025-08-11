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
                tabBar($selectedTab)
            }
        }
    }
}

extension TabBarView {
    // MARK: TabBar
    private func tabBar(_ selectedTab: Binding<TabItem>) -> some View {
        HStack(spacing: 60) {
                ForEach(TabItem.allCases, id: \.self) { tab in
                    tabButton(tab)
                }
            }
        .frame(maxWidth: .infinity, maxHeight: 80)
        .background(Color.white)
        .clipShape(RoundedCorner(radius: 44, corners: [.topLeft, .topRight]))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: -2)
        .background(ignoresSafeAreaEdges: .bottom)
    }
    
    // MARK: TabButton
    private func tabButton(_ tab: TabItem) -> some View {
        Button {
            selectedTab = tab
        } label: {
            Image(selectedTab == tab ? tab.selectedImage : tab.unselectedImage)
                .renderingMode(.template)
                .resizable()
                .frame(width: 32, height: 32)
                .foregroundColor(selectedTab == tab ? Color.rosyPink : Color.gray60)
        }
    }
}
