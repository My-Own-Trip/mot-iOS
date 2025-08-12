//
//  MyOrderedActivityModel.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

// 주문한 액티빅티 상세정보
struct MyOrderedActivityModel {
    let activityID: String
    let title: String
    let country: String
    let category: String
    let thumbnail: URL?
    let isVideo: Bool
    let price: Int
    let pointReward: Int
}
