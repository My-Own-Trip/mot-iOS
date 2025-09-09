//
//  ChatRoomStore.swift
//  Mot
//
//  Created by 아라 on 8/12/25.
//

import Foundation
import Combine

final class ChatRoomStore: MVIProtocol {
    @Published var state: State
    private let repository = ChatRepository.shared
    private let roomId: String
    
    init(roomId: String) {
        self.roomId = roomId
        
        state = State(
            firstLogId: nil,
            chatList: [],
            pendingMessage: [],
            currentInput: "",
            selectedImageList: [],
            isEnableSendButton: false,
            isRefreshing: false
        )
    }
    
    struct State {
        let firstLogId: String?
        let chatList: [ChatElement]
        let pendingMessage: [PendingChatModel]
        let currentInput: String
        let selectedImageList: [Data]
        let isEnableSendButton: Bool
        let isRefreshing: Bool
    }
    
    enum Intent {
        case onAppear
        case editingMessage(String)
        case addImage([Data])
        case deleteImage(Data)
        case sendMessage
        case resendMessage(PendingChatModel)
        case failedSend(PendingChatModel)
        case fetchHistory
        case onDisappear
    }
    
    func send(_ intent: Intent) {
        switch intent {
        case .onAppear:
            onAppear()
            
        case .editingMessage(let input):
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: state.pendingMessage,
                currentInput: input,
                selectedImageList: state.selectedImageList,
                isEnableSendButton: isEnableSendButton(),
                isRefreshing: state.isRefreshing
            )
            
        case .addImage(let images):
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: state.pendingMessage,
                currentInput: state.currentInput,
                selectedImageList: images,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
            
        case .deleteImage(let data):
            var newList = state.selectedImageList
            newList.removeAll(where: { $0 == data} )
            
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: state.pendingMessage,
                currentInput: state.currentInput,
                selectedImageList: newList,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
            
        case .sendMessage:
            if NetworkMoniteringService.shared.isConnected {
                sendMessage()
            } else {
                let item = PendingChatModel(roomId: roomId, content: state.currentInput, successFiles: [], failedFiles: state.selectedImageList)
                send(.failedSend(item))
                repository.addPendingChatLog(item.toDB())
            }
            
        case .resendMessage(let data):
            resendMessage(data)
            
        case .failedSend(let sendError):
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: state.pendingMessage + [sendError],
                currentInput: state.currentInput,
                selectedImageList: state.selectedImageList,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
            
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
            let pendingList = fetchFailedChatLogFromRealm()
            
            let firstLogId = preChatLog.isEmpty ? newChatLog.first?.chatID : preChatLog.count < 50 ? "0" : preChatLog.first?.chatID
            
            state = State(
                firstLogId: firstLogId,
                chatList: preChatList.merged(with: newChatList),
                pendingMessage: pendingList,
                currentInput: state.currentInput,
                selectedImageList: state.selectedImageList,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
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
        if let next = state.firstLogId,
           next != "0" {
            let preChatLog = repository.fetchChatLogs(roomId: roomId, next: next)
            let preChatList = preChatLog.toChatElements()
            
            let firstLogId = preChatLog.count < 50 ? "0" : preChatLog.first?.chatID
            
            state = State(
                firstLogId: firstLogId,
                chatList: preChatList.merged(with: state.chatList),
                pendingMessage: state.pendingMessage,
                currentInput: state.currentInput,
                selectedImageList: state.selectedImageList,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
        }
    }
    
    private func fetchFailedChatLogFromRealm() -> [PendingChatModel] {
        let failedLog = repository.fetchPendingChatLogs(roomId: roomId)
        
        return failedLog
    }
    
    private func sendMessage() {
        Task {
            
            let message = state.currentInput
            let files = state.selectedImageList
            var uploadedFiles: [String] = []
            
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: state.pendingMessage,
                currentInput: "",
                selectedImageList: [],
                isEnableSendButton: false,
                isRefreshing: state.isRefreshing
            )
            
            do {
                if !files.isEmpty {
                    let response = try await NetworkService.shared.uploadChatImage(roomId: roomId, files: files)
                    uploadedFiles = response.files
                }
                let request = ChatMessageRequest(content: message, files: uploadedFiles)
                let _ = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                
            } catch let error {
                print(error)
                let item = PendingChatModel(roomId: roomId, content: message, successFiles: uploadedFiles, failedFiles: files)
                send(.failedSend(item))
                repository.addPendingChatLog(item.toDB())
            }
        }
    }
    
    private func resendMessage(_ data: PendingChatModel) {
        Task {
            do {
                if !data.failedFiles.isEmpty {
                    let uploadResponse = try await NetworkService.shared.uploadChatImage(roomId: roomId, files: data.failedFiles)
                    let request = ChatMessageRequest(content: data.content, files: uploadResponse.files)
                    let _ = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                } else {
                    let request = ChatMessageRequest(content: data.content, files: data.successFiles)
                    let _ = try await NetworkService.shared.sendMessage(roomId: roomId, request)
                }
                
                repository.deletePendingChat(data)
            } catch {
                repository.deletePendingChat(data)
                repository.addPendingChatLog(data.toDB())
            }
            
            state = State(
                firstLogId: state.firstLogId,
                chatList: state.chatList,
                pendingMessage: repository.fetchPendingChatLogs(roomId: roomId),
                currentInput: state.currentInput,
                selectedImageList: state.selectedImageList,
                isEnableSendButton: state.isEnableSendButton,
                isRefreshing: state.isRefreshing
            )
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
        
        state = State(
            firstLogId: state.firstLogId,
            chatList: state.chatList.merged(with: newItem),
            pendingMessage: repository.fetchPendingChatLogs(roomId: roomId),
            currentInput: state.currentInput,
            selectedImageList: state.selectedImageList,
            isEnableSendButton: state.isEnableSendButton,
            isRefreshing: state.isRefreshing
        )
    }
}
