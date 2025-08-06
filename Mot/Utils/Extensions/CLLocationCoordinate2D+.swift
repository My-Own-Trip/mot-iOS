//
//  CLLocationCoordinate2D+.swift
//  Mot
//
//  Created by 김정윤 on 8/6/25.
//

import MapKit

// 각 Annotation을 구분짓기 위해 사용
extension CLLocationCoordinate2D: @retroactive Identifiable {
    public var id: String {
        "\(latitude),\(longitude)"
    }
}
