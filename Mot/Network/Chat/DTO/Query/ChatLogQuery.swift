//
//  ChatLogQuery.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatLogQuery {
    let roomId: String
    let next: String?
}

extension ChatLogQuery: Query {
    var itemList: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let next = next { items.append(.init(name: "next", value: next)) }
        items.append(.init(name: "room_id", value: roomId))
        return items
    }
}
