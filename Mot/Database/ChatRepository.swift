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
    
    func fetchChatLogs(roomId: String, next target: String? = nil) -> [ChatLogModel] {
        guard let realm else { return [] }
        
        let chatlogs = realm.objects(ChatRoomDB.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: true)
        
        // nextId가 없으면 최신 50개
        guard let nextId = target,
              let nextCreatedAt = chatlogs.first(where: { $0.chatId == nextId })?.createdAt else {
            return chatlogs.suffix(50).map { log in
                let sender = fetchUser(log.senderId)
                return log.toModel(sender)
            }
        }

        // nextCreatedAt보다 이전 날짜 중 50개
        let nextLogs = chatlogs.filter { $0.createdAt < nextCreatedAt }
        return Array(nextLogs.suffix(50)).map { log in
            let sender = fetchUser(log.senderId)
            return log.toModel(sender)
        }
    }
    
    func fetchUser(_ userId: String) -> SenderModel {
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
    
    func detectRealmURL() {
        guard let realm else { return }
        print("🥥", realm.configuration.fileURL ?? "Not Found Realm File URL")
    }
}
