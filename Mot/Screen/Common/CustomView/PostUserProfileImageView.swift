//
//  PostUserProfileImageView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct PostUserProfileImageView: View {
    private let url: URL?
    
    init(_ url: URL?) {
        self.url = url
    }
    
    var body: some View {
        if let url {
            ZStack {
                CustomKFImage(url: url)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            }
        } else {
            Circle()
                .fill(.rosyPink)
                .frame(width: 32, height: 32)
                .overlay {
                    Image(ImgName.TabBar.profileFill.rawValue)
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                }
        }
    }
}
