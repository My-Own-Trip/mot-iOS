//
//  ChatRepository.swift
//  Mot
//
//  Created by 아라 on 8/17/25.
//

import Foundation
import RealmSwift

final class ChatRepository<T: Object> {
    private let realm = try? Realm()
    
    func fetchChatLogs(roomId: String, next target: String? = nil) -> [ChatLogModel] {
        guard let realm else { return [] }
        
        let chatlogs = realm.objects(ChatRoomDB.self)
            .where { $0.roomId == roomId }
            .sorted(byKeyPath: "createdAt", ascending: false)
        
        // nextId가 없으면 최신 10개
        guard let nextId = target,
              let nextCreatedAt = chatlogs.first(where: { $0.chatId == nextId })?.createdAt else {
            return chatlogs.prefix(10).map { $0.toModel() }
        }

        // nextCreatedAt보다 이전 날짜 중 10개
        let nextLogs = chatlogs.filter { $0.createdAt < nextCreatedAt }
        return Array(nextLogs.prefix(10)).map { $0.toModel() }
    }
    
    func addChatLog(_ item: ChatRoomDB) {
        do {
            guard let realm else { return }
            try realm.write {
                realm.add(item)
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
        print(realm.configuration.fileURL ?? "Not Found Realm File URL")
    }
}
