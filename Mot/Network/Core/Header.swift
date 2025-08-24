//
//  Header.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

enum Header {
    case auth
    case apiKey
    case content
    case accept
    case multipart
    case refreshToken
    
    @BundleWrapper(BundleData.auth) private static var accessToken
    @BundleWrapper(BundleData.apiKey) private static var apiKeyValue
   
    
    private var dictionary: [String : String] {
        switch self {
        case .auth: [Key.auth.rawValue : KeychainManager.shared.load(key: .accessToken)]
        case .apiKey: [Key.apiKey.rawValue : Header.apiKeyValue]
        case .content: ["Content-Type" : "application/json"]
        case .accept: ["accept" : "application/json"]
        case .multipart: ["Content-Type" : "multipart/form-data"]
        case .refreshToken: ["RefreshToken": KeychainManager.shared.load(key: .refreshToken)]
        }
    }
    
    static func merge(_ headers: Header...) -> [String : String] {
        var dic: [String : String] = [:]
        
        for header in headers {
            for element in header.dictionary {
                dic[element.key] = element.value
            }
        }
        
        return dic
    }
}


extension Header {
    private enum Key: String {
        case auth = "Authorization"
        case apiKey = "SeSACKey"
    }
}
