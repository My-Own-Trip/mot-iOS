//
//  ReviewRateResponse.swift
//  Mot
//
//  Created by 김정윤 on 8/18/25.
//

import Foundation

struct ReviewRateResponse: Decodable {
    let data: [ReviewRate]
}

struct ReviewRate: Decodable {
    let rating: Double
    let count: Double
}

extension ReviewRateResponse {
    var rateString: String {
        var sum: Double = 0
        var cnt: Double = 0
        
        for review in data {
            sum += review.count * review.rating
            cnt += review.count
        }
        
        if cnt == 0 {
            return String("0.0 (0)")
        } else {
            let rate = String(format: "%.1f", (sum / cnt))
            let reviewCnt = " (\(Int(cnt)))"
            let result = rate + reviewCnt
            return result
        }
    }
}
