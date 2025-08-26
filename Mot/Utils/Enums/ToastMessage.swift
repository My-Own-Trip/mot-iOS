//
//  ToastMessage.swift
//  Mot
//
//  Created by 아라 on 8/21/25.
//

import Foundation

enum ToastMessage {
    case networkDisconnect
    case catchError(Int)
    
    var title: String {
        switch self {
        case .networkDisconnect: 
            return "네트워크 연결이 끊겼습니다."
        case .catchError(let status):
            switch status {
            case 400: return "필수값을 채워주세요."
            case 401: return "로그인 후 사용할 수 있습니다."
            case 403: return "탈퇴한 계정입니다."
            case 404: return "확인 후 다시 시도해주세요."
            case 419: return "로그인 정보가 만료되었습니다."
            case 420, 444, 445: return "잘못 된 접근입니다."
            case 429: return "잠시 후 다시 시도해주세요."
            case 500: return "서버 개발자에게 문의하세요."
            default: return "잘못된 요청입니다."
            }
        }
    }
    
    var imageName: String {
        switch self {
        case .networkDisconnect: 
            return "exclamationmark.circle.fill"
        case .catchError:
            return "exclamationmark.triangle.fill"
        }
    }
}
