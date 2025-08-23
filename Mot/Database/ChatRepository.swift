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
    
    func fetchChatList() -> [ChatRoomModel]{
        guard let realm else { return [] }
        
        let allLog = realm.objects(ChatRoomDB.self)
            .sorted(byKeyPath: "createdAt", ascending: false)
        
        var lastMessages: [ChatRoomModel] = []
        var roomIds: [String] = []
        var participant: ParticipantModel?
        var lastMessage: LastChatModel?
        
        for log in allLog {
            if !roomIds.contains(log.roomId) {
                roomIds.append(log.roomId)
                lastMessage = LastChatModel(chatID: log.chatId, roomID: log.roomId, content: log.content, updatedAt: (log.createdAt.toDate(.original) ?? Date()).relativeString(), files: Array(log.files))
                participant = log.senderId == UserDefaultsManager.userID ? nil : fetchParticipant(log.senderId)
            } else if participant == nil {
                participant = log.senderId == UserDefaultsManager.userID ? nil : fetchParticipant(log.senderId)
            }
            
            if let partner = participant,
               let last = lastMessage {
                lastMessages.append(ChatRoomModel(roomID: log.roomId, createdAt: log.createdAt, partner: partner, lastChat: last))
                
                participant = nil
                lastMessage = nil
            }
        }
        print("🧀", allLog)
        return lastMessages.sorted { $0.createdAt > $1.createdAt }
    }
    
    func fetchChatLogs(roomId: String, next target: String? = nil) -> [ChatLogModel] {
        guard let realm else { return [] }
        
        let chatlogs = realm.objects(ChatRoomDB.self)
            .where { $0.roomId == roomId && $0.chatId != "" }
            .sorted(byKeyPath: "createdAt", ascending: true)
        
        // nextId가 없으면 최신 50개
        guard let nextId = target,
              let nextCreatedAt = chatlogs.first(where: { $0.chatId == nextId })?.createdAt else {
            return chatlogs.suffix(50).map { log in
                let sender = fetchSender(log.senderId)
                return log.toModel(sender)
            }
        }

        // nextCreatedAt보다 이전 날짜 중 50개
        let nextLogs = chatlogs.filter { $0.createdAt < nextCreatedAt }
        return Array(nextLogs.suffix(50)).map { log in
            let sender = fetchSender(log.senderId)
            return log.toModel(sender)
        }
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
