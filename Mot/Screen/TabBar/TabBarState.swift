//
//  TabBarState.swift
//  Mot
//
//  Created by 김정윤 on 8/7/25.
//

import Foundation

// 탭바 표시 여부를 전역 상태로 관리하기 위해
class TabBarState: ObservableObject {
    @Published var isHidden = false
}
