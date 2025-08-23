//
//  LoginRouter.swift
//  Mot
//
//  Created by 김정윤 on 8/23/25.
//

import Foundation
import Alamofire

enum LoginRouter {
    case emailLogin(query: EmailLoginQuery)
}

extension LoginRouter: TargetType {
    var endPoint: String {
        return "/users/login"
    }
    
    var header: [String : String] {
        return Header.merge(.accept, .apiKey, .content)
    }
    
    var method: Alamofire.HTTPMethod {
        return .post
    }
    
    var queryItems: [URLQueryItem]? {
        return nil
    }
    
    var body: Data? {
        switch self {
        case .emailLogin(let query):
            return encoding(query)
        }
    }
    
    
}
