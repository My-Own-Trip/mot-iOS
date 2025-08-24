//
//  UserDefaults.swift
//  Mot
//
//  Created by 아라 on 8/11/25.
//

import Foundation

enum UserDefaultsManager {
    enum Key: String {
        case userID
        case unreadCount
    }
    
    @UserDefaultsWrapper(key: Key.userID.rawValue, defaultValue: Key.userID.rawValue)
    static var userID
    
    @UserDefaultsWrapper(key: Key.unreadCount.rawValue, defaultValue: Key.unreadCount.rawValue)
    static var unreadCount
}
