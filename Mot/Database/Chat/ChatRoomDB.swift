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
    @Persisted var senderId: String
    @Persisted var files: List<String>
    @Persisted var createdAt: String // 서버에서 받아온 시간만 저장
    @Persisted var isRead: Bool
    
    convenience init(chatId: String, roomId: String, content: String, senderId: String, files: List<String> = List<String>(), createdAt: String, isRead: Bool = true) {
        self.init()
        self.chatId = chatId
        self.roomId = roomId
        self.content = content
        self.senderId = senderId
        self.files = files
        self.createdAt = createdAt
        self.isRead = isRead
    }
}

final class UserDB: Object {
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

final class PendingChat: Object {
    @Persisted(primaryKey: true) var id: UUID
    @Persisted var roomId: String
    @Persisted var content: String
    @Persisted var successFiles: List<String>
    @Persisted var failedFiles: List<Data>
    @Persisted var createdAt: Date
    
    convenience init(id: UUID, roomId: String, content: String, successFiles: List<String> = List<String>(), failedFiles: List<Data> = List<Data>(), createdAt: Date = Date()) {
        self.init()
        self.id = id
        self.roomId = roomId
        self.content = content
        self.successFiles = successFiles
        self.failedFiles = failedFiles
        self.createdAt = createdAt
    }
}

extension ChatLogModel {
    func toDB() -> ChatRoomDB {
        return .init(
            chatId: chatID,
            roomId: roomID,
            content: content,
            senderId: sender.userID,
            files: files.toList(),
            createdAt: createdAt
        )
    }
}

extension SenderModel {
    func toDB() -> UserDB {
        return .init(
            userId: userID,
            nick: nick,
            profileImage: profileImage
        )
    }
}

extension ChatRoomDB {
    func toModel(_ sender: SenderModel) -> ChatLogModel {
        return .init(
            chatID: chatId,
            roomID: roomId,
            content: content,
            createdAt: createdAt,
            createdDateText: (createdAt.toDate(.original) ?? Date()).toString(.date),
            createdTimeText:  (createdAt.toDate(.original) ?? Date()).toString(.chatTime),
            sender: sender,
            files: Array(files)
        )
    }
}

extension UserDB {
    func toModel() -> SenderModel {
        return .init(
            userID: userId,
            nick: nick,
            profileImage: profileImage
        )
    }
    
    func toParticipant() -> ParticipantModel {
        return .init(
            userID: userId,
            nick: nick,
            profileImage: profileImage
        )
    }
}

extension PendingChat {
    func toModel() -> PendingChatModel {
        return .init(
            id: id,
            roomId: roomId,
            content: content,
            successFiles: Array(successFiles),
            failedFiles: Array(failedFiles)
        )
    }
}

