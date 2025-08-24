//
//  TokenStore.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation

actor TokenStore {
    // 토큰 갱신 작업
    private var refreshTokenTask: Task<TokenResponse, Error>?

    func refreshToken() async throws -> TokenResponse {
        if let task = refreshTokenTask {
            // 이전 요청이 있다면 기존 task를 기다려서 반환하기
            return try await task.value
        }
        
        // 들어온 작업이 없다면 새로운 refresh token task 생성
        let task = Task { () -> TokenResponse in
            // task 끝나면 nil로 초기화
            defer { refreshTokenTask = nil }
            
            // 토큰 갱신
            let result = try await NetworkService.shared.refreshToken()
            
            // refreshToken결과 KeyChain에 저장
            await MainActor.run {
                KeychainManager.shared.save(key: .accessToken, token: result.accessToken)
                KeychainManager.shared.save(key: .refreshToken, token: result.refreshToken)
            }
            
            // 갱신된 결과 반환
            return result
        }
        
        // 현재 진행 중인 task 저장 및 반환
        // - 이후에 요청이 또 들어오면 이 작업을 기다림
        refreshTokenTask = task
        return try await task.value // 성공 시 TokenResponse, 실패 시 throw Error
    }
}
