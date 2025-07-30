//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @State var selectedTab: TabItem = .home
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                switch selectedTab {
                case .home:
                    NavigationStack {
                        HomeView()
                    }
                case .community:
                    NavigationStack {
                        CommunityView()
                    }
                case .chat:
                    NavigationStack {
                        ChatView()
                    }
                case .profile:
                    NavigationStack {
                        ProfileView()
                    }
                }
                
                tabBar($selectedTab)
            }
            .frame(width: geometry.size.width)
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
