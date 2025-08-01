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
    let orinalPrice: Int
    let priceFinal: Int
    let tags: [String]
    let pointReward: Int
    let isAdvertisement: Bool
    let isKeep: Bool
    let keepCount: Int
}

extension ActivityModel {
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
    
    var prePrice: String {
        return (orinalPrice * 1000).formatted()
    }
    
    var price: String {
        return (priceFinal * 1000).formatted()
    }
    
    var rate: String {
        let diff = Double(orinalPrice - priceFinal) / Double(orinalPrice) * 100
        return "\(Int(diff))%"
    }
}
