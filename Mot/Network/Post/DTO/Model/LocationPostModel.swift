//
//  LocationPostModel.swift
//  Mot
//
//  Created by 아라 on 8/7/25.
//

import Foundation

struct LocationPostModel: Hashable {
    let postId, title, content: String
    let category: Category
    let country: Country
    let activityId: String
    let activityTitle: String
    var isLike: Bool
    let longitude, latitude: Double
    let files: [String]
    let userID, nick: String
    let profileImage: String?
    let createdAt: String
}

extension LocationPost {
    func toModel() -> LocationPostModel {
        let currentDate = Date()
        var createdAt = createdAt
        
        if let createdDate = createdAt.toDate(.original) {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .full
            createdAt = formatter.localizedString(for: createdDate, relativeTo: currentDate)
        }
        
        return .init(postId: postID,
                     title: title,
                     content: content,
                     category: Category(rawValue: category) ?? .none,
                     country: Country(rawValue: country) ?? .none,
                     activityId: activity.id,
                     activityTitle: activity.title,
                     isLike: isLike,
                     longitude: geolocation.longitude,
                     latitude: geolocation.latitude,
                     files: files,
                     userID: creator.userID,
                     nick: creator.nick,
                     profileImage: creator.profileImage,
                     createdAt: createdAt)
    }
}
