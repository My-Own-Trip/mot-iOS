//
//  ContentView.swift
//  Mot
//
//  Created by 아라 on 7/28/25.
//

import SwiftUI

struct TabBarView: View {
    @EnvironmentObject private var appState: AppState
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
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch appState.selectedTab {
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
                    NavigationStack(path: $appState.chatRoomPath) {
                        ChatRoomListView()
                            .navigationDestination(for: ChatRoomPathItem.self) { item in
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
            
            CustomTabBar(selectedTab: $appState.selectedTab)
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
        .onReceive(NotificationCenter.default.publisher(for: .openChatRoom)) { notification in
            guard let userInfo = notification.userInfo,
                  let roomId = userInfo["roomId"] as? String,
                  let nick = userInfo["nick"] as? String else { return }
            
            let item = ChatRoomPathItem(roomId: roomId, nick: nick)
            
            if appState.selectedTab != .chat {
                DispatchQueue.main.async {
                    appState.selectedTab = .chat // 다른 탭에 있다면 먼저 탭 전환
                }
            }
            // 약간의 딜레이 후 path 추가
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                appState.chatRoomPath = [item]
            }
        }
    }
}
