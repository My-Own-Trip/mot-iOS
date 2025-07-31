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
}

extension ChatRouter: TargetType {
    var endPoint: String {
        switch self {
        case .chatRoom:
            "/chats"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .chatRoom: .post
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .chatRoom: nil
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
        }
    }
    
    var header: [String: String] {
        return Header.merge(.apiKey, .auth, .accept)
    }
}

