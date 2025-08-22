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
    
    init(profileImageURL: URL?, nickname: String, createdAt: String,  isLike: Bool? = nil, buttonType: UserContentType, action: ( () -> Void)? = nil) {
        self.profileImageURL = profileImageURL
        self.nickname = nickname
        self.createdAt = createdAt
        self.action = action
        self.buttonType = buttonType
        self.isLike = isLike
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 1) {
            PostUserProfileImageView(profileImageURL)
            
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
                // 글쓴이가 나라면 보이게
                Image(systemName: buttonType.buttonEmptyImage)
                    .rotationEffect(.degrees(90))
                    .foregroundStyle(.gray75)
                    .debounce {
                        action?()
                    }
                    .hidden()
            }
        }
        .padding(.leading, 2)
    }
}

