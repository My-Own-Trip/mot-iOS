//
//  ChatRepository.swift
//  Mot
//
//  Created by 아라 on 8/17/25.
//

import Foundation
import RealmSwift

@MainActor
final class ChatRepository {
    static let shared = ChatRepository()
    private let realm = try? Realm()
    
    private init() { }
    
    func fetchChatList() -> [ChatRoomModel] {
        guard let realm else { return [] }

        // 채팅 로그를 생성일 기준으로 내림차순 정렬
        let allLogs = realm.objects(ChatRoomDB.self)
            .sorted(byKeyPath: "createdAt", ascending: false)
        
        // roomId 기준 마지막 메시지와 unread 개수 계산
        var roomDict: [String: (message: ChatRoomDB, unread: Int, partner: ParticipantModel?)] = [:]

        for log in allLogs {
            let isMine = log.senderId == AppStorageManager.shared.userID
            let partner = isMine ? nil : fetchParticipant(log.senderId)
            
            if let last = roomDict[log.roomId] {
                // 이미 확인 한 룸이면 unread += 1
                roomDict[log.roomId] = (last.message, log.isRead ? last.unread : last.unread + 1, last.partner ?? partner)
            } else {
                // 첨 보는 룸이면 마지막 메시지랑 unread = 1
                roomDict[log.roomId] = (log, log.isRead ? 0 : 1, partner)
            }
        }

        // ChatRoomModel로 변환
        let rooms = roomDict.values.map { item -> ChatRoomModel in
            let last = LastChatModel(
                chatID: item.message.chatId,
                roomID: item.message.roomId,
                content: item.message.content,
                createdAt: item.message.createdAt,
                updatedAt: (item.message.createdAt.toDate(.original) ?? Date()).relativeString(),
                files: Array(item.message.files)
            )
            return ChatRoomModel(
                roomID: item.message.roomId,
                createdAt: item.message.createdAt,
                partner: item.partner ?? ParticipantModel(userID: "", nick: "알수없음", profileImage: nil),
                lastChat: last,
                unread: item.unread
            )
        }

        return rooms.sorted { $0.createdAt > $1.createdAt }
    }
    
    func fetchChatLogs(roomId: String, next target: String? = nil) -> [ChatLogModel] {
        guard let realm else { return [] }
        
        let chatlogs = realm.objects(ChatRoomDB.self)
            .where { $0.roomId == roomId && $0.chatId != "" }
            .sorted(byKeyPath: "createdAt", ascending: true)
        
        let recentLogs: [ChatRoomDB]
        
        // nextId 있으면 nextCreatedAt보다 이전 날짜 중 50개
        if let nextId = target,
           let nextCreatedAt = chatlogs.first(where: { $0.chatId == nextId })?.createdAt {
            let nextLogs = chatlogs.filter { $0.createdAt < nextCreatedAt }
            recentLogs = Array(nextLogs.suffix(50))
        } else {  // nextId가 없으면 최신 50개
            recentLogs = Array(chatlogs.suffix(50))
        }
        
        // 로드 된 log는 읽음 처리
        do {
            try realm.write {
                for log in recentLogs where !log.isRead {
                    log.isRead = true
                }
            }
        } catch {
            print("Realm write error: \(error)")
        }
        
        return recentLogs.map { log in
            let sender = fetchSender(log.senderId)
            return log.toModel(sender)
        }
    }
    
    func fetchUnreadCount(roomId: String) -> Int {
        guard let realm else { return 0 }
        
        let allLogs = realm.objects(ChatRoomDB.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: false)
        
        return allLogs.prefix { !$0.isRead }.count
    }
    
    func fetchPendingChatLogs(roomId: String) -> [PendingChatModel] {
        guard let realm else { return [] }
        
        let chatlogs = realm.objects(PendingChat.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: true)
        
        return chatlogs.map { $0.toModel() }
    }
    
    func fetchSender(_ userId: String) -> SenderModel {
        guard let realm else {
            return SenderModel(userID: "", nick: "알수없음", profileImage: nil)
        }
        
        let user = realm.objects(UserDB.self)
            .where { $0.userId == userId }
        
        guard let first = user.first else {
            return SenderModel(userID: "", nick: "알수없음", profileImage: nil)
        }
        
        return first.toModel()
    }
    
    func fetchParticipant(_ userId: String) -> ParticipantModel {
        guard let realm else {
            return ParticipantModel(userID: "", nick: "알수없음", profileImage: nil)
        }
        
        let user = realm.objects(UserDB.self)
            .where { $0.userId == userId }
        
        guard let first = user.first else {
            return ParticipantModel(userID: "", nick: "알수없음", profileImage: nil)
        }
        
        return first.toParticipant()
    }
    
    func addChatLog(_ item: ChatRoomDB) {
        do {
            guard let realm else { return }
            try realm.write {
                realm.add(item, update: .modified)
                print("Realm 저장")
            }
        } catch {
            print("Realm 저장 실패")
        }
    }
    
    func addChatLogs(_ items: [ChatRoomDB]) {
        do {
            guard let realm else { return }
            try realm.write {
                realm.add(items, update: .modified)
                print("Realm 저장")
            }
        } catch {
            print("Realm 저장 실패")
        }
    }
    
    func addUser(_ item: UserDB) {
        do {
            guard let realm else { return }
            try realm.write {
                realm.add(item, update: .modified)
                print("Realm 저장")
            }
        } catch {
            print("Realm 저장 실패")
        }
    }
    
    func addPendingChatLog(_ item: PendingChat) {
        do {
            guard let realm else { return }
            try realm.write {
                realm.add(item, update: .modified)
                print("Realm 저장")
            }
        } catch {
            print("Realm 저장 실패")
        }
    }
    
    func removeAll() {
        do {
            guard let realm else { return }
            try realm.write {
                realm.deleteAll()
            }
        } catch {
            print("delete error")
        }
    }
    
    func deletePendingChat(_ item: PendingChatModel) {
        do {
            guard let realm else { return }
            try realm.write {
                if let chatToDelete = realm.object(ofType: PendingChat.self, forPrimaryKey: item.id) {
                    realm.delete(chatToDelete)
                    print("Realm 전송 실패 데이터 삭제 (재전송 성공)")
                } else {
                    print("삭제할 PendingChat 없음: \(item.id)")
                }
            }
        } catch {
            print("Realm 저장 실패")
        }
    }
    
    func detectRealmURL() {
        guard let realm else { return }
        print("🥥", realm.configuration.fileURL ?? "Not Found Realm File URL")
    }
}
