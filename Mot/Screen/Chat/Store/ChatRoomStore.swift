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
    private let repository = ChatRepository.shared
    private let roomId: String
    private var nextId: String?
    
    init(roomId: String) {
        self.roomId = roomId
        state.selectedImageList.reserveCapacity(5)
    }
    
    struct State {
        var firstLog: ChatLogModel?
        var chatList: [ChatElement] = []
        var pendingMessage: [FailedSendData] = []
        var currentInput = ""
        var selectedImageList: [Data] = []
        var isEnableSendButton = false
        var isRefreshing = false
    }
    
    enum Intent {
        case onAppear
        case editingMessage(String)
        case addImage([Data])
        case deleteImage(Data)
        case sendMessage
        case resendMessage(FailedSendData)
        case failedSend(FailedSendData)
        case fetchHistory
        case onDisappear
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            onAppear()
            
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
            
        case .fetchHistory:
            fetchChatLogFromRealm()
            
        case .onDisappear:
            SocketService.shared.disconnect()
        }
    }
}

extension ChatRoomStore {
    private func onAppear() {
        Task {
            let preChatLog = repository.fetchChatLogs(roomId: roomId)
            let preChatList = preChatLog.toChatElements()
            let newChatLog = await fetchChatLog(preChatLog.last?.createdAt)
            let newChatList = newChatLog.toChatElements()
            
            nextId = preChatLog.count < 50 ? "0" : preChatLog.first?.chatID
            state.firstLog = preChatLog.first
            state.chatList = preChatList.merged(with: newChatList)
            
            openSocket()
        }
    }
    
    private func openSocket() {
        Task {
            let stream = SocketService.shared.connect(to: roomId)
            
            for await log in stream {
                updateChatLog(log.toModel())
            }
        }
    }
    
    private func fetchChatLog(_ next: String? = nil) async -> [ChatLogModel] {
        do {
            let response = try await NetworkService.shared.fetchChatLog(roomId: roomId, next: next)
            let updateList = response.data.map { $0.toModel() }
            
            repository.addChatLogs(updateList.map { $0.toDB() })
            return updateList
        } catch {
            print(error)
        }
        return []
    }
    
    private func fetchChatLogFromRealm() {
        print(nextId)
        if let next = nextId,
           next != "0" {
            let preChatLog = repository.fetchChatLogs(roomId: roomId, next: next)
            let preChatList = preChatLog.toChatElements()
            
            nextId = preChatLog.count < 50 ? "0" : preChatLog.first?.chatID
            state.chatList = preChatList.merged(with: state.chatList)
        }
    }
    
    private func sendMessage() {
        Task {
            let message = state.currentInput
            let files = state.selectedImageList
            var uploadedFiles: [String] = []
            
            do {
                if !files.isEmpty {
                    let response = try await NetworkService.shared.uploadChatImage(roomId: roomId, files: files)
                    uploadedFiles = response.files
                }
                let request = ChatMessageRequest(content: message, files: uploadedFiles)
                let _ = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                
                state.currentInput = ""
            } catch let error as UploadError {
                print(error)
                send(.failedSend(.upload(message, files)))
            } catch let error as ChatError {
                print(error)
                send(.failedSend(.send(message, uploadedFiles)))
            }
        }
    }
    
    private func resendMessage(_ data: FailedSendData) {
        Task {
            do {
                let response: ChatMessageResponse
                
                switch data {
                case .upload(_, let dataFiles):
                    let uploadResponse = try await NetworkService.shared.uploadChatImage(roomId: roomId, files: dataFiles)
                    let request = ChatMessageRequest(content: nil, files: uploadResponse.files)
                    response = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                    
                case .send(let message, let files):
                    let request = ChatMessageRequest(content: message, files: files)
                    response = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                }
                
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
                updateChatLog(response.toModel())
            } catch {
                state.pendingMessage = state.pendingMessage.filter { $0 != data }
                state.pendingMessage.append(data)
            }
        }
    }
}

extension ChatRoomStore {
    private func isEnableSendButton() -> Bool {
        return !state.currentInput.trimTrailingWhitespaces().isEmpty
    }
    
    private func updateChatLog(_ item: ChatLogModel) {
        repository.addChatLog(item.toDB())
        
        let newItem = [item].toChatElements()
        state.chatList = state.chatList.merged(with: newItem)
    }
}

extension ChatRoomStore {
    enum FailedSendData: Equatable {
        case upload(String, [Data])
        case send(String, [String])
    }
}
