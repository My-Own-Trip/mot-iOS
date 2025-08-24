//
//  NetworkService + Login.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import Foundation
import Alamofire

extension NetworkService {
    // MARK: EmailLogin
    func emailLogin(query: EmailLoginQuery) async throws -> LoginResponse {
        let request = try LoginRouter.emailLogin(query: query).asURLRequest()
        let response = await session.request(request).serializingDecodable( LoginResponse.self).response
        return try handleResponse(response, domain: .login)
    }
}
