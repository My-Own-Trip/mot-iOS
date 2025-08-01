//
//  CustomKFImage.swift
//  Mot
//
//  Created by 김정윤 on 7/31/25.
//

import SwiftUI
import Kingfisher

struct CustomKFImage: View {
    let url: URL?
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        KFImage(url)
            .requestModifier(configureModifier())
            .placeholder({ // 이미지 받아오는동안 로딩 보여주기
                ProgressView()
            })
            .cancelOnDisappear(true) // 셀이 화면 밖에 있으면 다운로드 취소 
            .resizable()
            .frame(width: width, height: height)
            // 캐시 정책 나중에 같이 생각해보기
    }
    
    // 서버에서 이미지 받아오기 위해 헤더 넣어주기 
    private func configureModifier() -> AnyModifier {
        let request = AnyModifier { request in
            var requestBody = request
            requestBody.allHTTPHeaderFields = Header.merge(.apiKey, .auth)
            return requestBody
        }
        return request
    }
}
