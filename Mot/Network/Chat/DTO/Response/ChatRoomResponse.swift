//
//  ChatRoomResponse.swift
//  Mot
//
//  Created by 아라 on 7/31/25.
//

import Foundation

struct ChatRoomResponse: Decodable {
    let roomID, createdAt, updatedAt: String
    let participants: [Participant]
    let lastChat: LastChat?

    enum CodingKeys: String, CodingKey {
        case roomID = "room_id"
        case createdAt, updatedAt, participants, lastChat
    }
}

struct LastChat: Decodable {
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

struct Participant: Decodable {
    let userID, nick, introduction: String
    let profileImage: String?

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case nick, introduction, profileImage
    }
}

struct Sender: Decodable {
    let userID, nick, introduction: String
    let profileImage: String?
    
    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case nick, introduction
        case profileImage
    }
}
