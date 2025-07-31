//
//  NetworkService+Chat.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation
import Alamofire

extension NetworkService {
    func fetchChatRoom(_ userId: String) async throws -> ChatRoomResponse {
        let request = try ChatRouter.chatRoom(ChatRoomRequest(opponentId: userId)).asURLRequest()
        print(request)
        let response = await AF.request(request).serializingDecodable(ChatRoomResponse.self).response
        
        return try handleResponse(response, domain: .chat)
    }
    
    func fetchChatRoomList() async throws -> ChatRoomListResponse {
        let request = try ChatRouter.chatRoomList.asURLRequest()
        let response = await AF.request(request).serializingDecodable(ChatRoomListResponse.self).response
        
        return try handleResponse(response, domain: .chat)
    }
    
    func fetchChatLog(roomId id: String, next: String? = nil) async throws -> ChatLogResponse {
        let request = try ChatRouter.chatLog(ChatLogQuery(roomId: id, next: next)).asURLRequest()
        let response = await AF.request(request).serializingDecodable(ChatLogResponse.self).response
        
        return try handleResponse(response, domain: .chat)
    }
    
    func sendMessage(roomId id: String, _ request: ChatMessageRequest) async throws -> ChatMessageResponse {
        let request = try ChatRouter.sendMessage(id: id, request).asURLRequest()
        let response = try await AF.request(request).serializingDecodable(ChatMessageResponse.self).response
        
        return try handleResponse(response, domain: .chat)
    }
    
    func uploadChatImage(roomId: String, files: [Data] = []) async throws -> ChatImageUploadResponse {
        let router = ChatRouter.uploadChatImage(id: roomId, files: files)
        
        let request = try router.asURLRequest()
        let multipart = router.multipart!
        
        let response = await AF.upload(
            multipartFormData: multipart,
            with: request
        )
        .serializingDecodable(ChatImageUploadResponse.self).response
        
        return try handleResponse(response, domain: .chat)
    }
}
