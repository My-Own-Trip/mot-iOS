//
//  ChatListStore.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

final class ChatRoomListStore: MVIProtocol {
    @Published var state: State
    private let repository = ChatRepository.shared
    
    init() {
        self.state = State(
            isLoading: false,
            currentBannerPage: 0,
            bannerList: [],
            chatRoomList: [],
            isOpenedWebView: false
        )
    }
    
    struct State {
        let isLoading: Bool
        let currentBannerPage: Int
        let bannerList: [Banner]
        let chatRoomList: [ChatRoomModel]
        let isOpenedWebView: Bool
    }
    
    enum Intent {
        case onAppear
        case bannerTapped
        case updateOpenBannerState(Bool)
        case updateCurrentBannerPage(Int)
        case updateChatRoomList(roomId: String)
        case updateChatUnread(ChatRoomModel)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            Task {
                startLoading()
                
                let bannerList: [Banner]
                let chatList: [ChatRoomModel]
                
                bannerList = await fetchBannerList()
                if NetworkMoniteringService.shared.isConnected {
                    chatList = await fetchChatList()
                } else {
                    chatList = repository.fetchChatList()
                }
                
                state = State(
                    isLoading: false,
                    currentBannerPage: state.currentBannerPage,
                    bannerList: bannerList,
                    chatRoomList: chatList,
                    isOpenedWebView: state.isOpenedWebView
                )
            }
        case .updateChatRoomList:
            Task { [weak self] in
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard let self else { return }
                
                let updateList = await fetchChatList()
                state = State(
                    isLoading: state.isLoading,
                    currentBannerPage: state.currentBannerPage,
                    bannerList: state.bannerList,
                    chatRoomList: updateList,
                    isOpenedWebView: state.isOpenedWebView
                )
            }
            
        case .updateChatUnread(let item):
            AppStorageManager.shared.unreadCount = [item.roomID: item.unread]
            
        case .bannerTapped:
            state = State(
                isLoading: state.isLoading,
                currentBannerPage: state.currentBannerPage,
                bannerList: state.bannerList,
                chatRoomList: state.chatRoomList,
                isOpenedWebView: !state.isOpenedWebView
            )
            
        case .updateOpenBannerState(let isOpen):
            state = State(
                isLoading: state.isLoading,
                currentBannerPage: state.currentBannerPage,
                bannerList: state.bannerList,
                chatRoomList: state.chatRoomList,
                isOpenedWebView: isOpen
            )
            
        case .updateCurrentBannerPage(let page):
            state = State(
                isLoading: state.isLoading,
                currentBannerPage: page,
                bannerList: state.bannerList,
                chatRoomList: state.chatRoomList,
                isOpenedWebView: state.isOpenedWebView
            )
        }
    }
}

extension ChatRoomListStore {
    func fetchBannerList() async -> [Banner] {
        do {
            let response = try await NetworkService.shared.fetchBannerList()
            return response.data
        } catch {
            print(error)
            return []
        }
    }
    
    func fetchChatList() async -> [ChatRoomModel] {
        do {
            let response = try await NetworkService.shared.fetchChatRoomList()
            let activeChatRooms = response.data.filter { $0.lastChat != nil }
            
            let participants = activeChatRooms.map { $0.participants.map { $0.toDB() } }.flatMap { $0 }
            addUserToRealm(participants)
            
            return activeChatRooms.map { $0.toModel() }.map { model in
                var model = model
                model.unread = ChatRepository.shared.fetchUnreadCount(roomId: model.roomID)
                return model
            }
        } catch {
            print(error)
            return repository.fetchChatList()
        }
    }
    
    // TODO: 추후 이 과정은 채팅창이 생성될 때만 수행하도록 이동 예정
    func addUserToRealm(_ participants: [UserDB]) {
        for user in Set(participants) {
            repository.addUser(user)
        }
    }
    
    func startLoading() {
        state = State(
            isLoading: true,
            currentBannerPage: state.currentBannerPage,
            bannerList: state.bannerList,
            chatRoomList: state.chatRoomList,
            isOpenedWebView: state.isOpenedWebView
        )
    }
}
