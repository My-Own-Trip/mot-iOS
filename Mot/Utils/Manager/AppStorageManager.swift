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
    // -> objectWillChange.send()를 통해 뷰가 바뀔 것을 알려 UI 다시 그리도록 처리
    @AppStorage(AppStorageKey.accessToken.rawValue) var accessToken: String = "" {
        willSet { objectWillChange.send() }
    }
    
    @AppStorage(AppStorageKey.refreshToken.rawValue) var refreshToken: String = "" {
        willSet { objectWillChange.send() }
    }
    
    @AppStorage(AppStorageKey.isUser.rawValue) var isUser: Bool = false {
        willSet { objectWillChange.send() }
    }
    
    @AppStorage(AppStorageKey.deviceToken.rawValue) var deviceToken: String = "" {
        willSet { objectWillChange.send() }
    }
}
