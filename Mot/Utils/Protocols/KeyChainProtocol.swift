//
//  KeyChainProtocol.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation

protocol KeyChainProtocol {
    @discardableResult
    func save(key: KeyChainKey, token: String) -> Bool
    
    func load(key: KeyChainKey) -> String
    
    @discardableResult
    func delete(key: KeyChainKey) -> Bool 
}
