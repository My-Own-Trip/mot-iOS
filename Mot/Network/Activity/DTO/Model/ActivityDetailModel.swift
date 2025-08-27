//
//  ActivityDetailModel.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import Foundation

struct ActivityDetailModel {
    let id: String
    let title: String
    let desc: String
    let country: String
    let thumbnails: [String]
    let longitude: Double
    let latitude: Double
    let originalPrice: Int
    let priceFinal: Int
    let pointReward: Int
    let totalOrderCnt: Int
    let minHeight: Int
    let minAge: Int
    let maxParticipants: Int
    let keepCount: Int
    let isKeep: Bool
    let schedule: [Schedule]
    let reservationList: [ReservationDate]
    var reviewRate: String = ""
    let creator: ActivityCreatorModel
}

struct ActivityCreatorModel {
    let userId: String
    let nick: String
    let introduction: String
    let profileImage: String?
}

extension ActivityDetailModel {
    // 가격
    var previousPrice: String { // 할인 전 가격
        return originalPrice.formatted() + "원"
    }
    
    var currentPrice: String { // 할인 후 가격
        return priceFinal.formatted() + "원"
    }
    
    var rate: String { // 할인 비율 
        guard originalPrice > 0 else { return "0%" }

        let diff = Double(originalPrice - priceFinal)
        let percent = diff / Double(originalPrice) * 100

        return "\(Int(percent))%"
    }
    
    // Info
    var minAgeString: String {
        return "\(minAge)세"
    }
    
    var minHeightString: String {
        return "\(minHeight)cm"
    }
    
    var maxParticipantString: String {
        return "\(maxParticipants)명"
    }
}
