//
//  ChatRoomListModel.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

struct ChatRoomModel {
    let roomID, createdAt: String
    let partner: ParticipantModel
    let lastChat: LastChatModel?
}

struct ParticipantModel {
    let userID, nick: String
    let profileImage: String?
}

struct LastChatModel {
    let chatID, roomID, content: String
    let updatedAt: String
    let files: [String]
}

extension ChatRoom {
    func toModel() -> ChatRoomModel {
        var partner: Participant = Participant(userID: "", nick: "", introduction: "", profileImage: "")
        var last: LastChatModel?
        
        if let other = participants.filter({ $0.userID != UserDefaultsManager.userID }).first {
            partner = other
        }
        if let lastChat {
            last = lastChat.toModel()
        }
        
        return .init(
            roomID: roomID,
            createdAt: createdAt,
            partner: partner.toModel(),
            lastChat: last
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
}

extension LastChat {
    func toModel() -> LastChatModel? {
        return .init(
            chatID: chatID,
            roomID: roomID,
            content: content,
            updatedAt: updatedAt,
            files: files
        )
    }
}
