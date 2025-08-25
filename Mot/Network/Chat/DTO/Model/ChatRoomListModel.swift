//
//  ChatRoomListModel.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

struct ChatRoomModel: Hashable {
    let roomID, createdAt: String
    let partner: ParticipantModel
    let lastChat: LastChatModel
    var unread: Int
}

struct ParticipantModel: Hashable {
    let userID, nick: String
    let profileImage: String?
}

struct LastChatModel: Hashable {
    let chatID, roomID, content: String
    let createdAt: String
    let updatedAt: String
    let files: [String]
}

extension ChatRoom {
    func toModel() -> ChatRoomModel {
        var partner: Participant = Participant(userID: "", nick: "", introduction: "", profileImage: "")
        
        if let other = participants.filter({ $0.userID != AppStorageManager.shared.userID }).first {
            partner = other
        }
        
        return .init(
            roomID: roomID,
            createdAt: createdAt,
            partner: partner.toModel(),
            lastChat: lastChat?.toModel() ?? LastChatModel(chatID: "", roomID: "", content: "", createdAt: "", updatedAt: "", files: []),
            unread: 0
        )
    }
}

extension Participant {
    func toModel() -> ParticipantModel {
        return .init(
            userID: userID,
            nick: nick,
            profileImage: profileImage
        )
    }
    
    func toDB() -> UserDB {
        return .init(
            userId: userID,
            nick: nick,
            profileImage: profileImage
        )
    }
}

extension LastChat {
    func toModel() -> LastChatModel? {return .init(
            chatID: chatID,
            roomID: roomID,
            content: content,
            createdAt: createdAt,
            updatedAt: (updatedAt.toDate(.original) ?? Date()).relativeString(),
            files: files
        )
    }
}
