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
}

extension ChatRouter: TargetType {
    var endPoint: String {
        switch self {
        case .chatRoom, .chatRoomList:
            return "/chats"
        case .chatLog(let query):
            return "/chats/\(query.roomId)"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .chatRoom: .post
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
        case .chatRoomList, .chatLog:
            return nil
        }
    }
    
    var header: [String: String] {
        return Header.merge(.apiKey, .auth, .accept)
    }
}

