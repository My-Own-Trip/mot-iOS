//
//  BundleKey.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

enum BundleData: BundleKeyType {
    case baseURL
    case apiKey
    case auth
    case eventPath
    case userCode
    case appScheme
    
    var value: String {
        switch self {
        case .baseURL: "BaseURL"
        case .apiKey: "APIKey"
        case .auth: "Authorization"
        case .eventPath: "EventPath"
        case .userCode: "UserCode"
        case .appScheme: "AppScheme"
        }
    }
}
