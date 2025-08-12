//
//  ChatRoomStore.swift
//  Mot
//
//  Created by 아라 on 8/12/25.
//

import Foundation
import Combine

final class ChatRoomStore: MVIProtocol {
    @Published var state = State()
    private let roomId: String
    
    init(roomId: String) {
        self.roomId = roomId
    }
    
    struct State {
        var chatList: [ChatLogModel] = []
        var pendingMessage: [FailedSendData] = []
    }
    
    enum Intent {
        case onAppear
        case sendMessage(String?, [Data])
        case resendMessage(FailedSendData)
        case failedSend(FailedSendData)
        case onDisappear
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            // TODO: RealmDB에서 가져와서 마지막 채팅 내역 시간을 기준으로 아래 로그 요청
            fetchChatLog()
            openSocket()
            
        case .sendMessage(let message, let files):
            sendMessage(message, files: files)
            
        case .resendMessage(let data):
            resendMessage(data)
            
        case .failedSend(let sendError):
            state.pendingMessage.append(sendError)
            
        case .onDisappear:
            SocketService.shared.disconnect()
        }
    }
}

extension ChatRoomStore {
    private func openSocket() {
        Task {
            let stream = SocketService.shared.connect(to: roomId)
            
            for await log in stream {
                state.chatList.append(log.toModel())
            }
        }
    }
    
    private func fetchChatLog(_ next: String? = nil) {
        Task {
            do {
                let response = try await NetworkService.shared.fetchChatLog(roomId: roomId, next: next)
                
                state.chatList.append(contentsOf: response.data.map { $0.toModel() })
            } catch {
                print(error)
            }
        }
    }
    
    private func uploadChatImage(files: [Data]) -> [String] {
        if files.isEmpty { return [] }
        
        Task {
            do {
                let response = try await NetworkService.shared.uploadChatImage(roomId: roomId, files: files)
                
                return response.files
            } catch {
                print(error)
                return []
            }
        }
        
        return []
    }
    
    private func sendMessage(_ message: String?, files: [Data]) {
        if checkInvalidMessage(message) && files.isEmpty { return }
        
        let uploadFiles = uploadChatImage(files: files)
        let request = ChatMessageRequest(content: message, files: uploadFiles)
        
        Task {
            do {
                try await sendMessage(request)
            } catch {
                send(.failedSend( files.count != uploadFiles.count ? .upload(message, files) : .post(message, uploadFiles)))
                print(error)
            }
        }
    }
    
    private func sendMessage(_ request: ChatMessageRequest) async throws {
        try await NetworkService.shared.sendMessage(roomId: roomId, request)
    }
    
    private func resendMessage(_ data: FailedSendData) {
        Task {
            switch data {
            case .upload(let message, let dataFiles):
                let uploadFiles = uploadChatImage(files: dataFiles)
                let request = ChatMessageRequest(content: message, files: uploadFiles)
                
                try await sendMessage(request)
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
                
            case .post(let message, let stringFiles):
                let request = ChatMessageRequest(content: message, files: stringFiles)
                
                try await sendMessage(request)
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
            }
        }
    }
}

extension ChatRoomStore {
    private func checkInvalidMessage(_ message: String?) -> Bool {
        guard let message else { return true }
        var isInvalid = false
        
        for s in message {
            if s == " " { return true }
        }
        
        return isInvalid
    }
}

extension ChatRoomStore {
    enum FailedSendData: Equatable {
        case upload(String?, [Data])
        case post(String?, [String])
    }
}
