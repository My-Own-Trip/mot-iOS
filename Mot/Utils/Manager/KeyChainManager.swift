//
//  KeyChainManager.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation
import Security

/// Keychain 관련 작업을 처리하는 매니저
final class KeychainManager: KeyChainProtocol {
    private init() { }
    static let shared = KeychainManager()
    
    @discardableResult
    func save(key: KeyChainKey, token: String) -> Bool {
        guard let data = token.data(using: .utf8) else { return false }
        delete(key: key) // 기존 항목 삭제

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue, // 식별자
            kSecValueData as String: data // 실데이터
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func load(key: KeyChainKey) -> String {
        // 검색할 Keychain 항목 쿼리
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword, // Generic Password 타입
            kSecAttrAccount as String: key.rawValue,               // 항목 식별자
            kSecReturnData as String: kCFBooleanTrue!,    // 데이터 반환 요청
            kSecMatchLimit as String: kSecMatchLimitOne   // 단일 결과만 가져오기
        ]
        
        var item: AnyObject? = nil
        // Keychain에서 데이터 검색
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess,
              let data = item as? Data,
              let result = String(data: data, encoding: .utf8) else {
            return ""
        }
        
        return result
    }
 
    @discardableResult
    func delete(key: KeyChainKey) -> Bool {
        // 삭제할 데이터 쿼리
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess
    }
}

