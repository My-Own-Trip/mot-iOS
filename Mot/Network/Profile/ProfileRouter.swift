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
    case postReviewImage(query: ReviewQuery, data: Data)
}

extension ProfileRouter: TargetType {
    var endPoint: String {
        switch self {
        case .getMyProfile:
            return "/users/me/profile"
            
        case .getMyOrders:
            return "/orders"
            
        case .postReviewImage(let query, _):
            return "/activities/\(query.activityId)/reviews/files"
        }
    }
    
    var header: [String : String] {
        switch self {
        case .getMyProfile:
            return Header.merge(.apiKey, .auth, .accept)
            
        case .getMyOrders:
            return Header.merge(.apiKey, .auth, .accept)
            
        case .postReviewImage(let activityId, let query):
            return Header.merge(.apiKey, .auth, .multipart)
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .getMyProfile:
            return .get
            
        case .getMyOrders:
            return .get
            
        case .postReviewImage:
            return .post
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .getMyProfile:
            return nil
            
        case .getMyOrders:
            return nil
            
        case .postReviewImage:
            return nil
        }
    }
    
    var body: Data? {
        return nil
    }
    
    var multipart: MultipartFormData? {
        switch self {
        case .postReviewImage(let query, let data):
            let multipartFormData = MultipartFormData()
            multipartFormData.append(data, withName: "files", fileName: "mot_\(query.activityId)_\(query.userId)", mimeType: "image/jpeg")
            return multipartFormData
            
        default: return nil
        }
    }
}
