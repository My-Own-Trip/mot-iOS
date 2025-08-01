//
//  ChatRoomListResponse.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatRoomListResponse: Decodable {
    let data: [ChatRoom]
}

struct ChatRoom: Decodable {
    let roomID, createdAt, updatedAt: String
    let participants: [Participant]
    let lastChat: LastChat?

    enum CodingKeys: String, CodingKey {
        case roomID = "room_id"
        case createdAt, updatedAt, participants, lastChat
    }
}
