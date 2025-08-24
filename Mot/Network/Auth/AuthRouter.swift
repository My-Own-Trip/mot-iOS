//
//  AuthRouter.swift
//  Mot
//
//  Created by 김정윤 on 8/24/25.
//

import Foundation
import Alamofire

enum AuthRouter {
    case refresh
}

extension AuthRouter: TargetType {
    var endPoint: String {
        return "/auth/refresh"
    }
    
    var header: [String : String] {
        return Header.merge(.refreshToken)
    }
    
    var method: Alamofire.HTTPMethod {
        return .get
    }
    
    var queryItems: [URLQueryItem]? {
        return nil
    }
    
    var body: Data? {
        return nil
    }
    
    
}
