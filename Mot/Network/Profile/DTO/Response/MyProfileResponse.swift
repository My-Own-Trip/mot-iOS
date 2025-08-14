//
//  MyProfile.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation

struct MyProfileResponse: Decodable {
    let userId: String
    let email: String
    let nickname: String
    let profileImage: String?
    let phoneNum: String
    let introduction: String
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case email
        case nickname = "nick"
        case profileImage = "profile_image"
        case phoneNum
        case introduction
  }
}

extension MyProfileResponse {
    func toProfileModel() -> ProfileModel {
        return ProfileModel(
            userId: self.userId,
            email: self.email,
            nickname: self.nickname,
            profileImage: self.profileImage?.thumbURL,
            phoneNum: self.phoneNum,
            introduction: self.introduction
        )
    }
}
