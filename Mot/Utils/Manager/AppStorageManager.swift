//
//  AppStorageManager.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import SwiftUI
import Combine

final class AppStorageManager: ObservableObject {
    static let shared = AppStorageManager()
    private init() {}
    
    // willSet : 데이터 변경이 일어나기 직전에 실행됨
    @AppStorage(AppStorageKey.isUser.rawValue) var isUser: Bool = false {
        willSet { objectWillChange.send() }
    }
    
    @AppStorage(AppStorageKey.deviceToken.rawValue) var deviceToken: String = "" {
        willSet { objectWillChange.send() }
    }
    
    @AppStorage(AppStorageKey.userID.rawValue) var userID: String = "" {
        willSet { objectWillChange.send() }
    }
    
    @AppStorageDict(key: AppStorageKey.unreadCount.rawValue, defaultValue: [:]) var unreadCount: [String: Int] {
        willSet { objectWillChange.send() }
    }
    
    // AppStorage 내 데이터 전부 삭제 
    func clearAllAppStorage() {
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
        defaults.synchronize()
    }
}
