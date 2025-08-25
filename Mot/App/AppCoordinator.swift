//
//  AppState.swift
//  Mot
//
//  Created by 아라 on 8/24/25.
//

import Foundation

final class AppCoordinator: ObservableObject {
    static let shared = AppCoordinator()
    
    @Published var chatTabPath: [ChatTabPathItem] = []
    @Published var selectedTab: TabItem = .home
    
    private init() { }
    
    func navigateToChatRoom(roomId: String, nick: String) {
        let item = ChatTabPathItem(roomId: roomId, nick: nick)
        
        DispatchQueue.main.async {
            if self.selectedTab != .chat {
                
                self.selectedTab = .chat
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.chatTabPath = [item]
                }
            } else {
                if self.chatTabPath.first != item {
                    self.chatTabPath = [item]
                }
            }
        }
    }
    
    func shouldShowNotification(for roomId: String) -> Bool {
        return chatTabPath.first?.roomId != roomId
    }
}
