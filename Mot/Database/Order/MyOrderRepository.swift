//
//  MyOrderRepository.swift
//  Mot
//
//  Created by 김정윤 on 11/21/25.
//

import Foundation
import RealmSwift
import AVFoundation
import UIKit

final class MyOrderRepository {
    static let shared = MyOrderRepository()
    private init() {
        configureRealm()
    }
    
    private lazy var realm: Realm = {
        return try! Realm()
    }()
    
    private func configureRealm() {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.activity.live"
        ) else { return }
        
        let realmURL = groupURL.appendingPathComponent("default.realm")
        let config = Realm.Configuration(
            fileURL: realmURL,
            schemaVersion: 0
        )
        
        Realm.Configuration.defaultConfiguration = config
        print("📁 Realm 설정 완료: \(realmURL)")
    }
    
    func loadAllOrders() -> [MyOrderDB] {
        return Array(realm.objects(MyOrderDB.self))
    }
    
    func saveAllOrders(_ orders: [MyOrderDB]) {
        var orders = orders
        orders.sort { $0.reservationDateString < $1.reservationDateString }
        
        do {
            try realm.write {
                realm.add(orders, update: .modified)
            }
        } catch {
            print("save order error: \(error)")
        }
    }
}
