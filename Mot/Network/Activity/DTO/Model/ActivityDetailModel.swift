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
}

extension ActivityDetailModel {
    // 영상
    var thumbURL: URL? {
        @BundleWrapper(BundleData.baseURL) var baseURL
        let firstThumbnail = thumbnails.first ?? ""
        return URL(string: baseURL + firstThumbnail)
    }
    
    var isVideo: Bool {
        let firstThumbnail = thumbnails.first ?? ""
        let ext = firstThumbnail.suffix(3)
        return ext == "mp4"
    }
    
    // 가격
    var previousPrice: String { // 할인 전 가격
        return (originalPrice * 150).formatted() + "원"
    }
    
    var currentPrice: String { // 할인 후 가격
        return (priceFinal * 150).formatted() + "원"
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
