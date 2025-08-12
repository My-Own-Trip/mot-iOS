//
//  ChatLogModel.swift
//  Mot
//
//  Created by 아라 on 8/12/25.
//

import Foundation

struct ChatLogModel: Hashable {
    let chatID, roomID, content: String
    let createdAt: String // 서버에서 받아온 생성 날짜
    let createdText: String // 화면에 보여질 날짜
    let sender: SenderModel
    let files: [String]
}

struct SenderModel: Hashable {
    let userID, nick: String
    let profileImage: String?
}

extension ChatLog {
    func toModel() -> ChatLogModel {
        return .init(
            chatID: chatID,
            roomID: roomID,
            content: content,
            createdAt: createdAt,
            createdText: (createdAt.toDate(.original) ?? Date()).relativeString() ,
            sender: sender.toModel(),
            files: files
        )
    }
}

extension Sender {
    func toModel() -> SenderModel {
        return .init(
            userID: userID,
            nick: nick,
            profileImage: profileImage
        )
    }
}
