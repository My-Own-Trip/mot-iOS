//
//  NetworkService+Activity.swift
//  Mot
//
//  Created by 아라 on 7/30/25.
//

import Foundation
import Alamofire

extension NetworkService {
    func fetchNewActivityList(country: String? = nil, category: String? = nil) async throws -> NewActivityDTO {
        let request = try ActivityRouter.newActivity(country: country, category: category).asURLRequest()
        let response = await AF.request(request).serializingDecodable(NewActivityDTO.self).response
        return try handleResponse(response, domain: .activity)
    }
}
