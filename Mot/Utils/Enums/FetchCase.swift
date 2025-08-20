//
//  FetchCase.swift
//  Mot
//
//  Created by 김정윤 on 8/17/25.
//

import Foundation

/// 홈뷰 로딩 보이게 할 지 말 지
enum FetchCase {
    case filter // 필터링 했을 땐 로딩뷰 안 보이게
    case initialView // 처음 뷰 불러올 땐 로딩뷰 보이게 
}
