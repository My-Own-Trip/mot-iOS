//
//  ChatRouter.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation
import Alamofire

enum ChatRouter {
    case chatRoom(ChatRoomRequest)
    case chatRoomList
    case chatLog(ChatLogQuery)
    case uploadChatImage(id: String, files: [Data])
    case sendMessage(id: String, ChatMessageRequest)
}

extension ChatRouter: TargetType {
    var endPoint: String {
        switch self {
        case .chatRoom, .chatRoomList:
            return "/chats"
        case .chatLog(let query):
            return "/chats/\(query.roomId)"
        case .uploadChatImage(let id, _):
            return "/chats/\(id)/files"
        case .sendMessage(let id, _):
            return "/chats/\(id)"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .chatRoom, .uploadChatImage, .sendMessage: .post
        case .chatRoomList, .chatLog: .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .chatLog(let query):
            return query.itemList
        default:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .chatRoom(let request):
            do {
                let encoder = JSONEncoder()
                let bodyData = try encoder.encode(request)
                return bodyData
            } catch {
                return nil
            }
        case .sendMessage(_, let request):
            do {
                let encoder = JSONEncoder()
                let bodyData = try encoder.encode(request)
                return bodyData
            } catch {
                return nil
            }
        case .chatRoomList, .chatLog, .uploadChatImage:
            return nil
        }
    }
    
    var header: [String: String] {
        switch self {
        case .uploadChatImage:
            return Header.merge(.apiKey, .auth, .multipart)
        default:
            return Header.merge(.apiKey, .auth, .accept)
        }
    }
    
    var multipart: MultipartFormData? {
        switch self {
        case .uploadChatImage(let id, let files):
            let multiPartData = MultipartFormData()
            
            files.forEach {
                multiPartData.append($0, withName: "files",
                                     fileName: "mot_chat_\(id)_\(Date())",
                                     mimeType: "image/jpeg")
            }
            
            return multiPartData
        default:
            return nil
        }
    }
}

