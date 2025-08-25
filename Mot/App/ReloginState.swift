//
//  ReloginState.swift
//  Mot
//
//  Created by 김정윤 on 8/25/25.
//

import SwiftUI
import Combine

final class ReloginState: ObservableObject {
    static let shared = ReloginState()
    private init() { }
    
    // 418 에러 시 로그인 필요 알림
    @Published var showLoginAlert: Bool = false
}
