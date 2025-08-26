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
    let session = Session(interceptor: AuthInterceptor.shared)
    
    /// decodable 객체 처리
    func handleResponse<T: Decodable>(_ response: DataResponse<T, AFError>,
                                      domain: DomainError) throws -> T {
        switch response.result {
        case .success(let value):
            return value
        case .failure(_):
            guard let statusCode = response.response?.statusCode else { throw CommonError.unknownError }
            
            DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: .catchError,
                    object: statusCode
                )
            }
            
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
            case .login:
                throw LoginError(rawValue: statusCode) ?? CommonError.unknownError
            case .token:
                throw TokenError(rawValue: statusCode) ?? CommonError.unknownError
            case .chat:
                throw ChatError(rawValue: statusCode) ?? CommonError.unknownError
            default:
                throw CommonError.unknownError
            }
        }
    }
    
    /// delete처럼 decodable 객체가 오지 않는 경우 
    func handleDataResponse(_ response: DataResponse<Data, AFError>,
                            domain: DomainError) throws {
        guard let statusCode = response.response?.statusCode else { throw CommonError.unknownError }
        
        if (200..<300).contains(statusCode) {
            return // 성공
        }
        
        // 에러 처리
        if let commonError = CommonError(rawValue: statusCode) {
            throw commonError
        }
        
        switch domain {
        case .activity:
            throw ActivityError(rawValue: statusCode) ?? CommonError.unknownError
        case .community:
            throw communityError(rawValue: statusCode) ?? CommonError.unknownError
        default:
            throw CommonError.unknownError
        }
    }
}
