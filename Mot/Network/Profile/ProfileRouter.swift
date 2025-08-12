//
//  ProfileRouter.swift
//  Mot
//
//  Created by 김정윤 on 8/12/25.
//

import Foundation
import Alamofire

enum ProfileRouter {
    case getMyProfile
    case getMyOrders
}

extension ProfileRouter: TargetType {
    var endPoint: String {
        switch self {
        case .getMyProfile:
            return "/users/me/profile"
            
        case .getMyOrders:
            return "/orders"
        }
    }
    
    var header: [String : String] {
        return Header.merge(.apiKey, .auth, .accept)
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .getMyProfile:
            return .get
            
        case .getMyOrders:
            return .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .getMyProfile:
            return nil
            
        case .getMyOrders:
            return nil
        }
    }
    
    var body: Data? {
        return nil
    }    
}
