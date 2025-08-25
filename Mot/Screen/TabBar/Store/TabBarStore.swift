//
//  TabBarStore.swift
//  Mot
//
//  Created by 아라 on 8/24/25.
//

import Foundation

final class TabBarStore: MVIProtocol {
    @Published var state = State()
    private let repository = ChatRepository.shared
    
    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleOpenChatNotification(_:)),
            name: .openChatRoom,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleUpdateChatNotification(_:)),
            name: .updateChatRoom,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleErrorNotification(_:)),
            name: .catchError,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    struct State {
        var toastMessage: ToastMessage = .networkDisconnect
        var isHidden: Bool = false
        var isShowingToastMessage: Bool = false
    }
    
    enum Intent {
        case becomeVisibleToastMessage
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .becomeVisibleToastMessage:
            state.toastMessage = .networkDisconnect
            state.isShowingToastMessage = true
            
            Task {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                state.isShowingToastMessage = false
            }
        }
    }
}

extension TabBarStore {
    @objc private func handleOpenChatNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let roomId = userInfo["roomId"] as? String,
              let nick = userInfo["nick"] as? String else { return }
        
        AppCoordinator.shared.navigateToChatRoom(roomId: roomId, nick: nick)
    }
    
    @objc private func handleUpdateChatNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let roomId = userInfo["roomId"] as? String else { return }
        
        Task {
            do {
                let room = ChatRepository.shared.fetchChatList().first(where: { $0.roomID == roomId })
                let next = room?.lastChat.createdAt
                let response = try await NetworkService.shared.fetchChatLog(roomId: roomId, next: next)
                let data = response.data.map { $0.toDB() }
                
                ChatRepository.shared.addChatLogs(data)
            } catch {
                print(error)
            }
        }
    }
    
    @objc private func handleErrorNotification(_ notification: Notification) {
        guard let status = notification.object as? Int else { return }
        state.toastMessage = .catchError(status)
        state.isShowingToastMessage = true
        
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            state.isShowingToastMessage = false
        }
    }
}

struct ChatTabPathItem: Hashable {
    let roomId: String
    let nick: String
}
