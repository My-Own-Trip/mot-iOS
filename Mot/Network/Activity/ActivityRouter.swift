//
//  ActivityRouter.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

enum ActivityRouter {
    case newActivity(query: NewActivityQuery)
    case search(_ keyword: String)
    case banner
    case activity(query: ActivityQuery)
    case activityDetail(activityId: String)
    case keep(query: KeepQuery, activityId: String)
    case pay(query: PayQuery)
    case validateOrder(query: ValidatePaymentQuery)
    case getReviewRating(activityId: String)
}

extension ActivityRouter: TargetType {
    var endPoint: String {
        switch self {
        case .newActivity:
            "/activities/new"
        case .search:
            "/activities/search"
        case .banner:
            "/banners/main"
        case .activity:
            "/activities"
        case .activityDetail(let activityId):
            "/activities/\(activityId)"
        case .keep(_, let id):
            "/activities/\(id)/keep"
        case .pay:
            "/orders"
        case .validateOrder:
            "/payments/validation"
        case .getReviewRating(let activityId):
            "/activities/\(activityId)/reviews/reviews-ratings"
        }
    }
    
    var method: Alamofire.HTTPMethod {
        switch self {
        case .keep, .pay, .validateOrder:
            return .post
        default:
            return .get
        }
    }
    
    var queryItems: [URLQueryItem]? {
        switch self {
        case .newActivity(let query):
            return query.itemList
        case .search(let keyword):
            return [URLQueryItem(name: "title", value: keyword)]
            
        case .banner:
            return nil
            
        case .activity(let query):
            return query.itemList
            
        case .activityDetail:
            return nil
            
        case .keep:
            return nil
            
        case .pay:
            return nil
            
        case .validateOrder:
            return nil
            
        case .getReviewRating:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .keep(let query, _):
            return encoding(query)
            
        case .pay(let query):
            return encoding(query)
            
        case .validateOrder(let query):
            return encoding(query)
            
        default:
            return nil
        }
    }
    
    var header: [String: String] {
        return Header.merge(.apiKey, .auth, .accept, .content)
    }
}
