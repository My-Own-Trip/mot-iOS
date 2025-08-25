//
//  ChatListStore.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

final class ChatRoomListStore: MVIProtocol {
    @Published var state = State()
    private let repository = ChatRepository.shared
    
    struct State {
        var isLoading = false
        var currentBannerPage = 0
        var bannerList: [Banner] = []
        var chatRoomList: [ChatRoomModel] = []
        var isOpenedWebView = false
    }
    
    enum Intent {
        case onAppear
        case bannerTapped
        case updateChatRoomList(roomId: String)
        case updateChatUnread(ChatRoomModel)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            fetchBannerList()
            if NetworkMoniteringService.shared.isConnected {
                fetchChatList()
            } else {
                state.chatRoomList = repository.fetchChatList()
            }
            
        case .updateChatRoomList:
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.fetchChatList()
            }
            
        case .updateChatUnread(let item):
            AppStorageManager.shared.unreadCount = [item.roomID: item.unread]
            
        case .bannerTapped:
            state.isOpenedWebView.toggle()
        }
    }
}

extension ChatRoomListStore {
    func fetchBannerList() {
        Task {
            do {
                state.isLoading = true
                let response = try await NetworkService.shared.fetchBannerList()
                state.bannerList = response.data
                state.isLoading = false
            } catch {
                print(error)
            }
        }
    }
    
    func fetchChatList() {
        Task {
            do {
                let response = try await NetworkService.shared.fetchChatRoomList()
                let activeChatRooms = response.data.filter { $0.lastChat != nil }
                
                state.chatRoomList = activeChatRooms.map { $0.toModel() }.map { model in
                    var model = model
                    model.unread = ChatRepository.shared.fetchUnreadCount(roomId: model.roomID)
                    return model
                }
                
                let participants = activeChatRooms.map { $0.participants.map { $0.toDB() } }.flatMap { $0 }
                addUserToRealm(participants)
            } catch {
                print(error)
                state.chatRoomList = repository.fetchChatList()
            }
        }
    }
    
    // TODO: 추후 이 과정은 채팅창이 생성될 때만 수행하도록 이동 예정
    func addUserToRealm(_ participants: [UserDB]) {
        for user in Set(participants) {
            repository.addUser(user)
        }
    }
}
