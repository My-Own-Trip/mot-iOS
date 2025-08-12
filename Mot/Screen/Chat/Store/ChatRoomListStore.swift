//
//  ChatListStore.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

final class ChatRoomListStore: MVIProtocol {
    @Published var state = State()
    
    struct State {
        var isLoading = false
        var currentBannerPage = 0
        var bannerList: [Banner] = []
        var chatRoomList: [ChatRoomModel] = []
        var isOpenedWebView = false
        var isShowingChatRoom = (isPresent: false, userId: "")
    }
    
    enum Intent {
        case onAppear
        case bannerTapped
        case chatRoomTapped(userID: String)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            fetchBannerList()
            fetchChatList()
            
        case .bannerTapped:
            state.isOpenedWebView.toggle()
            
        case .chatRoomTapped(let userID):
            state.isShowingChatRoom = (true, userID)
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
                
                state.chatRoomList = response.data.filter { $0.lastChat != nil }.map { $0.toModel() }
            } catch {
                print(error)
            }
        }
    }
}
