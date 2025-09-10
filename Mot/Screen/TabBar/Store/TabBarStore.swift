//
//  TabBarStore.swift
//  Mot
//
//  Created by 아라 on 8/24/25.
//

import Foundation

final class TabBarStore: MVIProtocol {
    @Published var state = State(toastMessage: .networkDisconnect, isHidden: false, isShowingToastMessage: false)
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
        let toastMessage: ToastMessage
        let isHidden: Bool
        let isShowingToastMessage: Bool
    }
    
    enum Intent {
        case becomeVisibleToastMessage
        case tabBarHiddenState(Bool)
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .becomeVisibleToastMessage:
            state = State(toastMessage: .networkDisconnect, isHidden: state.isHidden, isShowingToastMessage: true)
            Task {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                state = State(toastMessage: .networkDisconnect, isHidden: state.isHidden, isShowingToastMessage: true)
            }
            
        case .tabBarHiddenState(let isHidden):
            state = State(
                toastMessage: state.toastMessage,
                isHidden: isHidden,
                isShowingToastMessage: state.isShowingToastMessage
            )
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
        state = State(toastMessage: .catchError(status), isHidden: state.isHidden, isShowingToastMessage: true)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            state = State(toastMessage: .catchError(status), isHidden: state.isHidden, isShowingToastMessage: false)
        }
    }
}

struct ChatTabPathItem: Hashable {
    let roomId: String
    let nick: String
}
