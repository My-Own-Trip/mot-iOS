//
//  DomainError.swift
//  Mot
//
//  Created by 김정윤 on 7/29/25.
//

import Foundation

// MARK: 도메인 별 에러
enum DomainError {
    case activity
    case community
    case chat
    case profile
    case login
    case token 
}

// MARK: 액티비티 내 에러
enum ActivityError: Int, Error {
    case invalidValue  = 400
    case notFound = 404
}

// MARK: 커뮤니티 내 에러
enum communityError: Int, Error {
    case invalidValue = 400
    case notFound = 404
    case permissionDenied = 445
    
}

// MARK: 채팅 내 에러 
enum ChatError: Int, Error {
    case invalidValue = 400
    case notFound = 404
    case permissionDenied = 445
}

// MARK: 프로필 내 에러
enum ProfileError: Int, Error {
    case wrongRequest = 400
    case notFound = 404
}

// MARK: 로그인 내 에러
enum LoginError: Int, Error {
    case invalidValue = 400
    case wrongAccount = 401
}

enum TokenError: Int, Error {
    case invalidRefreshToken = 401
    case expiredRefreshToken = 418
}
