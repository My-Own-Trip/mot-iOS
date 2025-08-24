//
//  TokenResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation

struct TokenResponse: Decodable {
    let accessToken: String
    let refreshToken: String
}
