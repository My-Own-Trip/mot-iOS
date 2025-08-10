//
//  NewActivityQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/7/25.
//

import Foundation

struct NewActivityQuery: Query {
 
    
    let country: String?
    let category: String?
    
    var itemList: [URLQueryItem] {
        var items: [URLQueryItem] = []
        
        if let country, !country.isEmpty {
            items.append(URLQueryItem(name: "country", value: country))
        }
        
        if let category, !category.isEmpty {
            items.append(URLQueryItem(name: "category", value: category))
        }
        
        return items
    }
}
