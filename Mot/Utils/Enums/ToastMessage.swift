//
//  ToastMessage.swift
//  Mot
//
//  Created by 아라 on 8/21/25.
//

import Foundation

enum ToastMessage: String {
    case networkDisconnect = "네트워크 연결이 끊겼습니다."
    
    var imageName: String {
        switch self {
        case .networkDisconnect: return "exclamationmark.circle.fill"
        }
    }
}
