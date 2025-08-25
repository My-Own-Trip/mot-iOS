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
    let createdDateText: String // 화면에 보여질 날짜
    let createdTimeText: String // 채팅 전송 시간
    let sender: SenderModel
    let files: [String]
    var bySelf: Bool {
        return sender.userID == AppStorageManager.shared.userID
    }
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
            createdDateText: (createdAt.toDate(.original) ?? Date()).toString(.date),
            createdTimeText:  (createdAt.toDate(.original) ?? Date()).toString(.chatTime),
            sender: sender.toModel(),
            files: files
        )
    }
    
    /// 안읽은 메세지
    func toDB() -> ChatRoomDB {
        return .init(
            chatId: chatID,
            roomId: roomID,
            content: content,
            senderId: sender.userID,
            createdAt: createdAt,
            isRead: false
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

extension ChatMessageResponse {
    func toModel() -> ChatLogModel {
        return .init(
            chatID: chatID,
            roomID: roomID,
            content: content,
            createdAt: createdAt,
            createdDateText: (createdAt.toDate(.original) ?? Date()).toString(.date),
            createdTimeText:  (createdAt.toDate(.original) ?? Date()).toString(.chatTime),
            sender: sender.toModel(),
            files: files
        )
    }
}
