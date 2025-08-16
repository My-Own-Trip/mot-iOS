//
//  ProfileEditResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/17/25.
//

import Foundation

struct ProfileEditResponse: Decodable {
    let userId: String
    let email: String
    let nick: String
    let profileImage: String?
    let phoneNum: String?
    let introduction: String
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case email
        case nick
        case profileImage
        case phoneNum
        case introduction
    }
}
