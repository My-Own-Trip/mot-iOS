//
//  ActivityModel.swift
//  Mot
//
//  Created by 김정윤 on 8/1/25.
//

import Foundation

struct ActivityModel: Identifiable {
    var id: UUID = UUID()
    let activityID: String
    let title: String
    let country: String
    let category: String
    let thumbnails: [String]
    let longitude: Double
    let latitude: Double
    let originalPrice: Int
    let priceFinal: Int
    let tags: [String]
    let pointReward: Int
    let isAdvertisement: Bool
    let isKeep: Bool
    let keepCount: Int
}

extension ActivityModel {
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
    
    // 태그
    var tagCategory: String {
        guard !tags.isEmpty else { return "" }
        let tag = tags.first ?? ""
        return String(tag.split(separator: " ")[0])
    }
    
    var tagName: String {
        guard !tags.isEmpty else { return "" }
        let tag = tags.first ?? ""
        return String(tag.split(separator: " ")[1])
    }
    
    var tagImageName: String {
        return tagCategory == "Hot" ? ImgName.Icon.hot.rawValue : ImgName.Icon.flower.rawValue
    }
    
    // 가격
    var previousPrice: String { // 할인 전 가격
        return (originalPrice * 150).formatted() + "원"
    }
    
    var currentPrice: String { // 할인 후 가격
        return (priceFinal * 150).formatted() + "원"
    }
    
    var rate: String { // 할인 비율
        let diff = Double(originalPrice - priceFinal) / Double(originalPrice) * 100
        return "\(Int(diff))%"
    }
}
