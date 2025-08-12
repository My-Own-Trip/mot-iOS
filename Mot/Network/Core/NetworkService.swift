//
//  NetworkService.swift
//  Mot
//
//  Created by 김정윤 on 7/29/25.
//

import Foundation
import Alamofire

final class NetworkService {
    private init() { }
    static let shared = NetworkService()
    
    func handleResponse<T: Decodable>(_ response: DataResponse<T, AFError>,
                                      domain: DomainError) throws -> T {
        switch response.result {
        case .success(let value):
            return value
        case .failure(_):
            guard let statusCode = response.response?.statusCode else { throw CommonError.unknownError }
            
            // 기본 에러 처리
            if let commonError = CommonError(rawValue: statusCode) {
                throw commonError
            }
            
            // 기본 에러 외 처리
            switch domain {
            case .activity:
                throw ActivityError(rawValue: statusCode) ?? CommonError.unknownError
            case .community:
                throw communityError(rawValue: statusCode) ?? CommonError.unknownError
            case .chat:
                throw ChatError(rawValue: statusCode) ?? CommonError.unknownError
            default:
                throw CommonError.unknownError
            }
        }
    }
}
