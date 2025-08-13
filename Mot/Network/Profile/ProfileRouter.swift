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
    case postReviewContent(activityId: String, query: ReviewContentQuery)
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
            
        case .postReviewContent(let activityId, _):
            return "/activities/\(activityId)/reviews"
        }
    }
    
    var header: [String : String] {
        switch self {
        case .getMyProfile:
            return Header.merge(.apiKey, .auth, .accept)
            
        case .getMyOrders:
            return Header.merge(.apiKey, .auth, .accept)
            
        case .postReviewImage:
            return Header.merge(.apiKey, .auth, .multipart)
            
        case .postReviewContent:
            return Header.merge(.apiKey, .auth, .accept, .content)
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
            
        case .postReviewContent:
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
            
        case .postReviewContent(let activityId, _):
            return [URLQueryItem(name: "activity_id", value: activityId)]
        }
    }
    
    var body: Data? {
        switch self {
        case .postReviewContent(_, let query):
            return encoding(query)
            
        default: return nil
        }
        
    }
    
    var multipart: MultipartFormData? {
        switch self {
        case .postReviewImage(let query, let data):
            let multipartFormData = MultipartFormData()
            multipartFormData.append(data, withName: "files", fileName: "mot_\(query.activityId)_\(query.userId).jpeg", mimeType: "image/jpeg")
            return multipartFormData
            
        default: return nil
        }
    }
}
