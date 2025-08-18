//
//  ProfileEditQuery.swift
//  Mot
//
//  Created by 김정윤 on 8/16/25.
//

import Foundation

struct ProfileEditQuery: Codable {
    let nick: String
    let profileImage: String?
    let introduction: String
}
