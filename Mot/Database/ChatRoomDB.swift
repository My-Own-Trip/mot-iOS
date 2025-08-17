//
//  ChatRoomTable.swift
//  Mot
//
//  Created by 아라 on 8/17/25.
//

import Foundation
import RealmSwift

final class ChatRoomDB: Object {
    @Persisted(primaryKey: true) var chatId: String
    @Persisted var roomId: String
    @Persisted var content: String
    @Persisted var sender: SenderDB
    @Persisted var files: List<String>
    @Persisted var createdAt: String // 서버에서 받아온 시간만 저장
    
    convenience init(chatId: String, roomId: String, content: String, sender: SenderDB, files: List<String> = List<String>(), createdAt: String) {
        self.init()
        self.chatId = chatId
        self.roomId = roomId
        self.content = content
        self.sender = sender
        self.files = files
        self.createdAt = createdAt
    }
}

final class SenderDB: Object {
    @Persisted(primaryKey: true) var userId: String
    @Persisted var nick: String
    @Persisted var profileImage: String?
    
    convenience init(userId: String, nick: String, profileImage: String? = nil) {
        self.init()
        self.userId = userId
        self.nick = nick
        self.profileImage = profileImage
    }
}

extension ChatLogModel {
    func toDB() -> ChatRoomDB {
        return .init(
            chatId: chatID,
            roomId: roomID,
            content: content,
            sender: sender.toDB(),
            files: files.toList(),
            createdAt: createdAt
        )
    }
}

extension SenderModel {
    func toDB() -> SenderDB {
        return .init(
            userId: userID,
            nick: nick,
            profileImage: profileImage
        )
    }
}

extension ChatRoomDB {
    func toModel() -> ChatLogModel {
        return .init(
            chatID: chatId,
            roomID: roomId,
            content: content,
            createdAt: createdAt,
            createdDateText: (createdAt.toDate(.original) ?? Date()).toString(.date),
            createdTimeText:  (createdAt.toDate(.original) ?? Date()).toString(.chatTime),
            sender: sender.toModel(),
            files: Array(files)
        )
    }
}

extension SenderDB {
    func toModel() -> SenderModel {
        return .init(
            userID: userId,
            nick: nick,
            profileImage: profileImage
        )
    }
}
