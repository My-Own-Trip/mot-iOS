//
//  NewActivityModel.swift
//  Mot
//
//  Created by 아라 on 8/8/25.
//

import Foundation

struct NewActivityModel: Hashable {
    let activityID, title: String
    let country: Country
    let thumbnail: String
    let price: Int
}

extension NewActivity {
    func toModel() -> NewActivityModel {
        var thumnail = ""
        
        if let first = thumbnails.first(where: { $0.suffix(3) != "mp4"}) {
            thumnail = first
        }
        
        return .init(
            activityID: activityID,
            title: title,
            country: Country(rawValue: country) ?? .none,
            thumbnail: thumnail,
            price: price.priceFinal
        )
    }
}
