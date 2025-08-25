//
//  AppStorageDict.swift
//  Mot
//
//  Created by 김정윤 on 8/25/25.
//

import Foundation

// 딕셔너리를 AppStorage에 Data로 저장 <-> Data를 딕셔너리로 로드 
@propertyWrapper
struct AppStorageDict {
    let key: String
    let defaultValue: [String: Int]
    
    var wrappedValue: [String: Int] {
        get {
            if let data = UserDefaults.standard.data(forKey: key),
               let dict = try? JSONDecoder().decode([String: Int].self, from: data) {
                return dict
            }
            return defaultValue
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: key)
            }
        }
    }
}
