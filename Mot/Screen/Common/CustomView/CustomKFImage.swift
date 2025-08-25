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
    
    var body: some View {
        KFImage(url)
            .requestModifier(configureModifier())
            .placeholder({ // 이미지 받아오는동안 로딩 보여주기
                ProgressView()
            })
            .retry(maxCount: 3)
            .cancelOnDisappear(true) // 셀이 화면 밖에 있으면 다운로드 취소
            .resizable()
            .onSuccess { result in
                print(result.cacheType)
            }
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
