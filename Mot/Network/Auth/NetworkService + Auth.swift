//
//  NetworkService + Auth.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation
import Alamofire

extension NetworkService {
    // MARK: RefreshToken
    func refreshToken() async throws -> TokenResponse {
        let request = try AuthRouter.refresh.asURLRequest()
        let response = await session.request(request).serializingDecodable(TokenResponse.self).response
        return try handleResponse(response, domain: .login)
    }
}
