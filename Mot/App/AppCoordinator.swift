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
    
    func updateChatRoom(_ roomId: String) async throws {
        do {
            let room = await ChatRepository.shared.fetchChatList().first(where: { $0.roomID == roomId })
            let next = room?.lastChat.createdAt
            let response = try await NetworkService.shared.fetchChatLog(roomId: roomId, next: next)
            let data = response.data.map { $0.toDB() }
            
            await ChatRepository.shared.addChatLogs(data)
        } catch {
            print(error)
        }
    }
}

struct ChatRoomPathItem: Hashable {
    let roomId: String
    let nick: String
}
