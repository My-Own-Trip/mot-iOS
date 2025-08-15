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
    private var lastChatInfo: (userId: String, createdText: String) = ("", "")
    
    init(roomId: String) {
        self.roomId = roomId
        state.selectedImageList.reserveCapacity(5)
    }
    
    struct State {
        var chatList: [[[ChatLogModel]]] = [] // 날짜 별로, 보낸 사람 및 시간대 별로, 채팅 로그
        var pendingMessage: [FailedSendData] = []
        var lastMessage: ChatLogModel? = nil
        var currentInput = ""
        var selectedImageList: [Data] = []
        var isEnableSendButton = false
    }
    
    enum Intent {
        case onAppear
        case editingMessage(String)
        case addImage([Data])
        case deleteImage(Data)
        case sendMessage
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
            
        case .editingMessage(let input):
            state.currentInput = input
            state.isEnableSendButton = isEnableSendButton()
            
        case .addImage(let images):
            state.selectedImageList = images
            state.isEnableSendButton = isEnableSendButton()
            
        case .deleteImage(let data):
            state.selectedImageList.removeAll(where: { $0 == data})
            state.isEnableSendButton = isEnableSendButton()
            
        case .sendMessage:
            sendMessage()
            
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
                updateChatLog(log.toModel())
            }
        }
    }
    
    private func fetchChatLog(_ next: String? = nil) {
        Task {
            do {
                let response = try await NetworkService.shared.fetchChatLog(roomId: roomId, next: next)
                
                state.chatList = groupingChatLog(response.data.map { $0.toModel() })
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
    
    private func sendMessage() {
        let message = state.currentInput
        let files = state.selectedImageList
        let uploadFiles = uploadChatImage(files: files)
        let request = ChatMessageRequest(content: message, files: uploadFiles)
        
        Task {
            do {
                let _ = try await sendMessage(request)
                state.currentInput = ""
//                updateChatLog(response.toModel())
            } catch {
                send(.failedSend( files.count != uploadFiles.count ? .upload(message, files) : .post(message, uploadFiles)))
            }
        }
    }
    
    private func sendMessage(_ request: ChatMessageRequest) async throws -> ChatMessageResponse {
        return try await NetworkService.shared.sendMessage(roomId: roomId, request)
    }
    
    private func resendMessage(_ data: FailedSendData) {
        Task {
            switch data {
            case .upload(let message, let dataFiles):
                let uploadFiles = uploadChatImage(files: dataFiles)
                let request = ChatMessageRequest(content: message, files: uploadFiles)
                
                let response = try await sendMessage(request)
                
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
                updateChatLog(response.toModel())
            case .post(let message, let stringFiles):
                let request = ChatMessageRequest(content: message, files: stringFiles)
                
                let response = try await sendMessage(request)
                
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
                updateChatLog(response.toModel())
            }
        }
    }
}

extension ChatRoomStore {
    private func isEnableSendButton() -> Bool {
        return !state.currentInput.trimTrailingWhitespaces().isEmpty || !state.selectedImageList.isEmpty
    }
    
    func groupingChatLog(_ logs: [ChatLogModel]) -> [[[ChatLogModel]]] {
        var result: [[[ChatLogModel]]] = []
        
        for (idx, log) in logs.enumerated() {
            if idx == logs.count - 1 {
                state.lastMessage = log
            }
            
            // 1. 같은 날짜
            if let dateIndex = result.firstIndex(where: { $0.first?.first?.createdDateText == log.createdDateText }) {
                let dateGroup = result[dateIndex]
                
                // 2. 같은 sender + time
                if let senderTimeIndex = dateGroup.firstIndex(where: { $0.first?.sender.userID == log.sender.userID && $0.first?.createdTimeText == log.createdTimeText }) {
                    result[dateIndex][senderTimeIndex].append(log)
                } else {
                    result[dateIndex].append([log])
                }
            } else {
                result.append([[log]])
            }
        }
        
        return result
    }
    
    private func updateChatLog(_ item: ChatLogModel) {
        state.lastMessage = item
        
        if var lastDateGroup = state.chatList.last {
            if var lastSenderTimeGroup = lastDateGroup.last,
               let lastMessage = lastSenderTimeGroup.last,
               lastMessage.sender.userID == item.sender.userID,
               lastMessage.createdTimeText == item.createdTimeText {
                
                lastSenderTimeGroup.append(item)
                state.chatList[state.chatList.count - 1][lastDateGroup.count - 1] = lastSenderTimeGroup
            } else {
                state.chatList[state.chatList.count - 1].append([item])
            }
        } else {
            state.chatList.append([[item]])
        }
    }
}

extension ChatRoomStore {
    enum FailedSendData: Equatable {
        case upload(String?, [Data])
        case post(String?, [String])
    }
}
