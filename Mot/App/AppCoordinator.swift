//
//  AppState.swift
//  Mot
//
//  Created by 아라 on 8/24/25.
//

import Foundation

final class AppCoordinator: ObservableObject {
    static let shared = AppCoordinator()
    
    @Published var chatRoomPath: [ChatRoomPathItem] = []
    @Published var selectedTab: TabItem = .home
    
    private init() { }
    
    func navigateToChatRoom(roomId: String, nick: String) {
        let item = ChatRoomPathItem(roomId: roomId, nick: nick)
        
        DispatchQueue.main.async {
            if self.selectedTab != .chat {
                
                self.selectedTab = .chat
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.chatRoomPath = [item]
                }
            } else {
                if self.chatRoomPath.first != item {
                    self.chatRoomPath = [item]
                }
            }
        }
    }
    
    func shouldShowNotification(for roomId: String) -> Bool {
        return chatRoomPath.first?.roomId != roomId
    }
}

struct ChatRoomPathItem: Hashable {
    let roomId: String
    let nick: String
}
