//
//  CommonError.swift
//  Mot
//
//  Created by 김정윤 on 7/29/25.
//

import Foundation

// MARK: 기본 공통 에러
enum CommonError: Int, Error {
    case invalidAccessToken = 401
    case invalidUserId = 403
    case expiredAccessToken = 419
    case invalidKey = 420
    case overcallAPI = 429
    case wrongRequest = 444
    case serverError = 500
    case unknownError
}
