//
//  BundleWrapper.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation

@propertyWrapper
struct BundleWrapper {
    var key: String
    
    var wrappedValue: String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            fatalError("\(key) not found in Info.plist")
        }
        return value
    }
    
    init(_ type: BundleKeyType) {
        key = type.value
    }
}
