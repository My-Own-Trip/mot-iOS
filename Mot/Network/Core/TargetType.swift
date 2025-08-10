//
//  TargetType.swift
//  Mot
//
//  Created by 김정윤 on 7/29/25.
//

import Foundation
import Alamofire

protocol TargetType: URLRequestConvertible {
    var baseURL: String { get }
    var endPoint: String { get }
    var header: [String: String] { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem]? { get }
    var body: Data? { get }
    var multipart: MultipartFormData? { get }
}

extension TargetType {
    var baseURL: String {
        @BundleWrapper(BundleData.baseURL) var bundleURL
        return bundleURL
    }
    
    var multipart: MultipartFormData? {
        return nil
    }
}

extension TargetType {
    func asURLRequest() throws -> URLRequest {
        let baseURL = try baseURL.asURL()
        let endPoint = baseURL.appendingPathComponent(endPoint)
        var request = try URLRequest(url: endPoint, method: method)
        request.allHTTPHeaderFields = header
        request.httpBody = body
        guard let queryItems else { return request }
        request.url?.append(queryItems: queryItems)
        return request
    }
    
    func encoding<T: Encodable>(_ data: T) -> Data? {
        let encoder = JSONEncoder()
        return try? encoder.encode(data)
    }
}
