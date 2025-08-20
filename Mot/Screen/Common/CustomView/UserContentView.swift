//
//  UserContentView.swift
//  Mot
//
//  Created by 김정윤 on 8/20/25.
//

import SwiftUI

struct UserContentView: View {
    private let profileImageURL: URL?
    private let nickname: String
    private let createdAt: String
    private let action: (() -> Void)?
    private var buttonType: UserContentType
    private var isLike: Bool?
    
    init(profileImageURL: URL?, nickname: String, createdAt: String,  isLike: Bool? = nil, buttonType: UserContentType, action: ( () -> Void)?) {
        self.profileImageURL = profileImageURL
        self.nickname = nickname
        self.createdAt = createdAt
        self.action = action
        self.buttonType = buttonType
        self.isLike = isLike
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 1) {
            if let profileImageURL {
                CustomKFImage(url: profileImageURL)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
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
            
            VStack(alignment: .leading, spacing: 4) {
                Text(nickname)
                    .font(.semiboldCaption1)
                    .foregroundStyle(.gray90)
                
                Text(createdAt)
                    .font(.mediumCaption2)
                    .foregroundStyle(.gray60)
            }
            .padding(.vertical, 1)
            .padding(.leading, 8)
            
            Spacer()
        
            if let isLike, buttonType == .postMain {
                Image(isLike ? buttonType.buttonFilledImage : buttonType.buttonEmptyImage)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(isLike ? .yellowGold : .gray60)
                    .debounce {
                        action?()
                    }
            } else {
                Image(buttonType.buttonEmptyImage)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(.gray60)
                    .debounce {
                        action?()
                    }
            }
        }
        .padding(.leading, 2)
    }
}

