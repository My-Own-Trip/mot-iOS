//
//  AuthInterceptor.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import Foundation
import Alamofire
import SwiftUI

final class AuthInterceptor: RequestInterceptor {
    private init() { }
    static let shared = AuthInterceptor()
    private let tokenStore = TokenStore()
    
    func adapt(_ urlRequest: URLRequest, for session: Session, completion: @escaping (Result<URLRequest, any Error>) -> Void) {
        var request = urlRequest
        request.allHTTPHeaderFields = Header.merge(.apiKey, .auth)
        completion(.success(request))
    }
    
    func retry(_ request: Request, for session: Session, dueTo error: any Error, completion: @escaping (RetryResult) -> Void) {
        guard let response = request.task?.response as? HTTPURLResponse else {
            completion(.doNotRetryWithError(error))
            return
        }
        
        guard response.statusCode == 419 else {
            completion(.doNotRetry)
            return
        }
        
        print("⭐️ 토큰 리프레시!!")
        Task {
            do {
                // 이미 refresh 중이면 기다리기, 아니면 갱신
                _ = try await tokenStore.refreshToken()
                completion(.retry)  // 갱신 후 재시도
            } catch {
                // 418에러(재로그인 필요)
                DispatchQueue.main.async {
                    ReloginState.shared.showLoginAlert = true
                }
                completion(.doNotRetryWithError(error))
            }
        }
    }
}
