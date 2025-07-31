//
//  BannerResponse.swift
//  Mot
//
//  Created by 김정윤 on 7/31/25.
//

import Foundation

struct BannerResponse: Decodable {
    let data: [Banner]
}

struct Banner: Decodable {
    let name: String
    let imageUrl: String
    let payload: Payload
}

struct Payload: Decodable {
    let type: String
    let value: String
    
    var isWebView: Bool {
        return type == "WEBVIEW"
    }
}


extension Banner {
    var imageURL: URL? {
        @BundleWrapper(BundleData.baseURL) var bundleURL
        guard let url = URL(string: bundleURL + imageUrl) else { return nil }
        return url
    }
}
