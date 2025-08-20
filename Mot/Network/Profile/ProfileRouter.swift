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
    case postReviewImage(query: ReviewImageQuery, data: Data)
    case postReviewContent(activityId: String, query: CreateReviewQuery)
    case postProfileImage(userId: String, data: Data)
    case putProfileEdit(query: ProfileEditQuery)
    case getReviewDetail(query: ReviewDetailQuery)
    case putReview(activityId: String, reviewId: String, query: UpdateReviewQuery)
    case deleteReview(activityId: String, reviewId: String)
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
            
        case .postProfileImage:
            return "/users/profile/image"
            
        case .putProfileEdit:
            return "/users/me/profile"
            
        case .getReviewDetail(let query):
            return "/activities/\(query.activityId)/reviews/\(query.reviewId)"
            
        case .putReview(let activityId, let reviewId, _):
            return "/activities/\(activityId)/reviews/\(reviewId)"
            
        case .deleteReview(let activityId, let reviewId):
            return "/activities/\(activityId)/reviews/\(reviewId)"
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
            
        case .postProfileImage:
            return Header.merge(.apiKey, .auth, .multipart)
            
        case .putProfileEdit:
            return Header.merge(.apiKey, .auth, .content, .auth)
            
        case .getReviewDetail:
            return Header.merge(.apiKey, .auth, .accept)
            
        case .putReview:
            return Header.merge(.apiKey, .auth, .content, .auth)
            
        case .deleteReview:
            return Header.merge(.apiKey, .auth, .content, .auth)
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
            
        case .postProfileImage:
            return .post
            
        case .putProfileEdit:
            return .put
            
        case .getReviewDetail:
            return .get
            
        case .putReview:
            return .put
            
        case .deleteReview:
            return .delete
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
        
        case .postProfileImage:
            return nil
            
        case .putProfileEdit:
            return nil
            
        case .getReviewDetail:
            return nil
            
        case .putReview:
            return nil
            
        case .deleteReview:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .postReviewContent(_, let query):
            return encoding(query)
            
        case .putProfileEdit(let query):
            return encoding(query)
            
        case .putReview(_, _, let query):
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
            
        case .postProfileImage(let userId, let data):
            let multipartFormData = MultipartFormData()
            multipartFormData.append(data, withName: "profile", fileName: "mot_\(userId)_profile.jpeg", mimeType: "image/jpeg")
            return multipartFormData
            
        default: return nil
        }
    }
}
