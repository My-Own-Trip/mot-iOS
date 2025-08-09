//
//  ChatLogResponse.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatLogResponse: Decodable {
    let data: [ChatLog]
}

struct ChatLog: Decodable {
    let chatID, roomID, content, createdAt: String
    let updatedAt: String
    let sender: Sender
    let files: [String]

    enum CodingKeys: String, CodingKey {
        case chatID = "chat_id"
        case roomID = "room_id"
        case content, createdAt, updatedAt, sender, files
    }
}
